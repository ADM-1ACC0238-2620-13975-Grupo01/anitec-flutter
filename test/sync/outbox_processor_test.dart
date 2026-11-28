import 'dart:convert';

import 'package:anitec_flutter/core/database/app_database.dart';
import 'package:anitec_flutter/core/outbox/outbox.dart';
import 'package:anitec_flutter/core/sync/outbox_processor.dart';
import 'package:anitec_flutter/livestock/data/livestock_mappers.dart';
import 'package:anitec_flutter/livestock/domain/livestock.dart';
import 'package:anitec_flutter/sanitary/data/sanitary_mappers.dart';
import 'package:anitec_flutter/sanitary/domain/health_event.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/db.dart';
import '../support/fakes.dart';

void main() {
  late FakeAdapter adapter;
  late AppDatabase db;
  late OutboxQueue queue;
  late OutboxProcessor processor;

  const animalBody = {
    'tag': 'A-1',
    'name': 'Luna',
    'status': 'Saludable',
    'herdId': 1,
  };

  setUp(() {
    adapter = FakeAdapter({});
    db = memoryDb();
    queue = OutboxQueue(db);
    processor = OutboxProcessor(fakeDio(adapter), db);
  });

  Future<List<PendingOperationRow>> rows() => queue.watchAll().first;

  Future<int> queueAnimal({String key = 'key-animal'}) async {
    final localId = await queue.enqueue(
      kind: OutboxKinds.createAnimal,
      body: animalBody,
      idempotencyKey: key,
    );
    await db
        .into(db.animals)
        .insert(
          Animal(
            id: localId,
            name: 'Luna',
            status: 'Saludable',
            herdId: 1,
          ).toCompanion(),
        );
    return localId;
  }

  Future<int> queueEvent(int animalId, {String key = 'key-event'}) async {
    final localId = await queue.enqueue(
      kind: OutboxKinds.createHealthEvent,
      body: {
        'animalId': animalId,
        'type': 'Vacuna',
        'date': '2026-10-10',
        'description': 'Aftosa',
      },
      idempotencyKey: key,
    );
    await db
        .into(db.healthEvents)
        .insert(
          HealthEvent(
            id: localId,
            animalId: animalId,
            type: 'Vacuna',
            date: '2026-10-10',
          ).toCompanion(),
        );
    return localId;
  }

  test('nothing to send is done', () async {
    expect(await processor.run(), SyncOutcome.done);
    expect(adapter.requests, isEmpty);
  });

  test(
    'sends an animal with its key and swaps the local copy for the real one',
    () async {
      await queueAnimal();
      adapter.responses['POST animals'] = (
        201,
        {
          'id': 50,
          'tag': 'A-1',
          'name': 'Luna',
          'status': 'Saludable',
          'herdId': 1,
          'version': 1,
        },
      );

      expect(await processor.run(), SyncOutcome.done);

      expect(adapter.requests.single.headers['Idempotency-Key'], 'key-animal');
      expect(jsonDecode(jsonEncode(adapter.requests.single.body)), animalBody);
      expect((await db.select(db.animals).get()).map((a) => a.id), [50]);
      expect(await rows(), isEmpty);
    },
  );

  test('sends the oldest change first and points a record of an offline animal to the real id', () async {
    final animalLocal = await queueAnimal();
    final eventLocal = await queueEvent(animalLocal);
    adapter.responses['POST animals'] = (
      201,
      {'id': 50, 'tag': 'A-1', 'name': 'Luna', 'status': 'S', 'herdId': 1},
    );
    adapter.responses['POST health-events'] = (
      201,
      {'id': 70, 'animalId': 50, 'type': 'Vacuna', 'date': '2026-10-10'},
    );

    expect(await processor.run(), SyncOutcome.done);

    expect(adapter.requests.map((r) => r.path), ['animals', 'health-events']);
    final sentEvent = jsonDecode(jsonEncode(adapter.requests.last.body));
    expect(sentEvent['animalId'], 50);
    expect((await db.select(db.healthEvents).get()).map((e) => e.id), [70]);
    expect((await db.select(db.healthEvents).get()).single.animalId, 50);
    expect(eventLocal, lessThan(0));
    expect(await rows(), isEmpty);
  });

  test(
    'a record of an animal that was never sent fails as a dependency',
    () async {
      await queueEvent(-9);

      expect(await processor.run(), SyncOutcome.done);

      final row = (await rows()).single;
      expect(row.failed, isTrue);
      expect(row.lastError, OutboxFailures.dependency);
      expect(adapter.requests, isEmpty);
    },
  );

  test(
    'without a connection the change stays and the run is retried later',
    () async {
      await queueAnimal();
      adapter.offline = true;

      expect(await processor.run(), SyncOutcome.retry);

      final row = (await rows()).single;
      expect(row.failed, isFalse);
      expect(row.attempts, 1);
    },
  );

  test(
    'a retried animal looks for the first try instead of creating a duplicate',
    () async {
      final local = await queueAnimal();
      adapter.offline = true;
      await processor.run(); // first ambiguous failure: attempts becomes 1
      adapter.offline = false;
      adapter.requests.clear();
      adapter.responses['GET animals'] = (
        200,
        [
          {'id': 50, 'tag': 'A-1', 'name': 'Luna', 'status': 'S', 'herdId': 1},
        ],
      );

      expect(await processor.run(), SyncOutcome.done);

      expect(adapter.requests.where((r) => r.method == 'POST'), isEmpty);
      expect((await db.select(db.animals).get()).map((a) => a.id), [50]);
      expect(local, lessThan(0));
    },
  );

  test(
    'server errors are retried and then given up after five tries',
    () async {
      await queueEvent(5);
      adapter.responses['POST health-events'] = (500, null);

      for (
        var attempt = 1;
        attempt < OutboxProcessor.maxServerAttempts;
        attempt++
      ) {
        expect(await processor.run(), SyncOutcome.retry);
      }
      expect((await rows()).single.failed, isFalse);

      expect(await processor.run(), SyncOutcome.done);
      final row = (await rows()).single;
      expect(row.failed, isTrue);
      expect(row.lastError, OutboxFailures.server);
    },
  );

  for (final (status, reason) in [
    (400, OutboxFailures.rejected),
    (403, OutboxFailures.forbidden),
    (404, OutboxFailures.notFound),
    (409, OutboxFailures.conflict),
    (412, OutboxFailures.conflict),
  ]) {
    test('a $status answer marks the change as $reason and goes on', () async {
      await queueEvent(5, key: 'refused');
      await queueEvent(5, key: 'accepted');
      var call = 0;
      adapter.handler = (options) {
        call++;
        return call == 1
            ? (status, null)
            : (201, {'id': 70, 'animalId': 5, 'type': 'Vacuna', 'date': 'd'});
      };

      expect(await processor.run(), SyncOutcome.done);

      final remaining = await rows();
      expect(remaining.single.failed, isTrue);
      expect(remaining.single.lastError, reason);
      expect(remaining.single.idempotencyKey, 'refused');
      expect(
        (await db.select(db.healthEvents).get()).any((e) => e.id == 70),
        isTrue,
      );
    });
  }

  test('a 401 stops the run and keeps the change', () async {
    await queueEvent(5);
    adapter.responses['POST health-events'] = (401, null);

    expect(await processor.run(), SyncOutcome.stopped);

    expect((await rows()).single.failed, isFalse);
  });

  test('retryFailed puts refused changes back in line', () async {
    await queueEvent(5);
    adapter.responses['POST health-events'] = (400, null);
    await processor.run();
    expect((await rows()).single.failed, isTrue);

    await processor.retryFailed();

    final row = (await rows()).single;
    expect(row.failed, isFalse);
    expect(row.attempts, 0);
    expect(row.lastError, isNull);
  });

  test(
    'discardFailed removes the refused changes and the local records they made',
    () async {
      await queueEvent(5);
      adapter.responses['POST health-events'] = (400, null);
      await processor.run();
      expect(await db.select(db.healthEvents).get(), hasLength(1));

      await processor.discardFailed();

      expect(await rows(), isEmpty);
      expect(await db.select(db.healthEvents).get(), isEmpty);
    },
  );

  test(
    'a change queued before keys existed is sent with a stable key',
    () async {
      await db
          .into(db.pendingOperations)
          .insert(
            PendingOperationsCompanion.insert(
              kind: OutboxKinds.createHealthEvent,
              localId: -1,
              payload: jsonEncode({
                'animalId': 5,
                'type': 'Vacuna',
                'date': 'd',
              }),
              createdAt: 1000,
            ),
          );
      adapter.offline = true;
      await processor.run();
      await processor.run();

      final keys = adapter.requests
          .map((r) => r.headers['Idempotency-Key'])
          .toSet();
      expect(keys, hasLength(1));
      expect(keys.single, startsWith('legacy-'));
    },
  );

  test('activities and financial records are sent to their routes', () async {
    await queue.enqueue(
      kind: OutboxKinds.createActivity,
      body: {'title': 'Vacunar', 'date': '2026-10-25'},
    );
    await queue.enqueue(
      kind: OutboxKinds.createFinancialRecord,
      body: {'ownerId': 7, 'amount': 10.5},
    );
    adapter.responses['POST farm-events'] = (
      201,
      {'id': 3, 'ownerId': 7, 'title': 'Vacunar', 'date': '2026-10-25'},
    );
    adapter.responses['POST financial-records'] = (
      201,
      {'id': 4, 'ownerId': 7, 'amount': 10.5, 'date': 'd'},
    );

    expect(await processor.run(), SyncOutcome.done);

    expect(adapter.requests.map((r) => r.path), [
      'farm-events',
      'financial-records',
    ]);
    expect((await db.select(db.activities).get()).single.id, 3);
    expect((await db.select(db.financialRecords).get()).single.id, 4);
  });
}
