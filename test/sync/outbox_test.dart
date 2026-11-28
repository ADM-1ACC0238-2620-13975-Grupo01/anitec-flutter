import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/core/outbox/offline_create.dart';
import 'package:anitec_flutter/core/outbox/outbox.dart';
import 'package:anitec_flutter/core/outbox/pending_sync.dart';
import 'package:anitec_flutter/livestock/data/livestock_mappers.dart';
import 'package:anitec_flutter/livestock/domain/livestock.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/db.dart';
import '../support/fakes.dart';

void main() {
  group('OutboxQueue', () {
    test('gives each change the next negative id and keeps its key', () async {
      final db = memoryDb();
      var asked = 0;
      final queue = OutboxQueue(db, onEnqueue: () => asked++);

      final first = await queue.enqueue(
        kind: OutboxKinds.createAnimal,
        body: {'name': 'A'},
        idempotencyKey: 'key-1',
      );
      final second = await queue.enqueue(
        kind: OutboxKinds.createActivity,
        body: {'title': 'B'},
      );

      expect(first, -1);
      expect(second, -2);
      expect(first.isPendingSync, isTrue);
      expect(asked, 2);
      final rows = await queue.watchAll().first;
      expect(rows.map((r) => r.localId), [-1, -2]);
      expect(rows.first.idempotencyKey, 'key-1');
      expect(rows.last.idempotencyKey, isNotEmpty);
      expect(rows.first.payload, '{"name":"A"}');
    });

    test('positive ids are not pending', () {
      expect(5.isPendingSync, isFalse);
      expect(0.isPendingSync, isFalse);
    });
  });

  group('createOrQueue', () {
    late FakeAdapter adapter;
    const body = {
      'tag': 'A-1',
      'name': 'Luna',
      'status': 'Saludable',
      'herdId': 1,
    };

    Future<CreateResult<Animal>> create({
      required List<Animal> cached,
      required List<int> localCache,
      required OutboxQueue queue,
    }) {
      return createOrQueue<Animal>(
        dio: fakeDio(adapter),
        queue: queue,
        kind: OutboxKinds.createAnimal,
        path: 'animals',
        body: body,
        parse: animalFromJson,
        cacheCreated: (created) async => cached.add(created),
        cacheLocal: (localId, _) async => localCache.add(localId),
      );
    }

    setUp(() => adapter = FakeAdapter({}));

    test(
      'online: sends an Idempotency-Key and caches the created record',
      () async {
        adapter.responses['POST animals'] = (
          201,
          {'id': 50, 'name': 'Luna', 'status': 'Saludable', 'herdId': 1},
        );
        final db = memoryDb();
        final cached = <Animal>[];
        final local = <int>[];

        final result = await create(
          cached: cached,
          localCache: local,
          queue: OutboxQueue(db),
        );

        expect(result, isA<Created<Animal>>());
        expect(cached.single.id, 50);
        expect(local, isEmpty);
        expect(await OutboxQueue(db).watchAll().first, isEmpty);
        final key = adapter.requests.single.headers['Idempotency-Key'];
        expect(key, isA<String>());
        expect((key as String).length, greaterThan(20));
      },
    );

    test(
      'offline: queues the change under the same key and caches a local copy',
      () async {
        adapter.offline = true;
        final db = memoryDb();
        final cached = <Animal>[];
        final local = <int>[];

        final result = await create(
          cached: cached,
          localCache: local,
          queue: OutboxQueue(db),
        );

        expect(result, isA<Queued<Animal>>());
        expect((result as Queued<Animal>).localId, -1);
        expect(local, [-1]);
        expect(cached, isEmpty);
        final row = (await OutboxQueue(db).watchAll().first).single;
        expect(row.kind, OutboxKinds.createAnimal);
        expect(
          row.idempotencyKey,
          adapter.requests.single.headers['Idempotency-Key'],
        );
      },
    );

    test('a server refusal is rethrown and nothing is queued', () async {
      adapter.responses['POST animals'] = (400, null);
      final db = memoryDb();

      await expectLater(
        create(cached: [], localCache: [], queue: OutboxQueue(db)),
        throwsA(
          isA<AppException>().having(
            (e) => e.error,
            'error',
            isA<ValidationError>(),
          ),
        ),
      );
      expect(await OutboxQueue(db).watchAll().first, isEmpty);
    });
  });
}
