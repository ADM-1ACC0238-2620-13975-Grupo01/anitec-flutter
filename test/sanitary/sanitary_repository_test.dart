import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/core/outbox/offline_create.dart';
import 'package:anitec_flutter/core/outbox/pending_sync.dart';
import 'package:anitec_flutter/sanitary/data/sanitary_repository_impl.dart';
import 'package:anitec_flutter/sanitary/domain/health_event.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/db.dart';
import '../support/fakes.dart';

void main() {
  late FakeAdapter adapter;
  late SanitaryRepositoryImpl repository;

  const draft = HealthEventDraft(
    animalId: 1,
    type: HealthTypes.incident,
    date: '2026-10-10',
    description: 'Mastitis',
    veterinarian: 'Vera',
    nextDueDate: '2026-10-20',
    baseVersion: 2,
  );

  Matcher failsWith<T extends AppError>() =>
      throwsA(isA<AppException>().having((e) => e.error, 'error', isA<T>()));

  setUp(() {
    final db = memoryDb();
    adapter = FakeAdapter({});
    repository = SanitaryRepositoryImpl(fakeDio(adapter), db);
  });

  group('create', () {
    test(
      'online: posts every field with an Idempotency-Key and caches the answer',
      () async {
        adapter.responses['POST health-events'] = (
          201,
          {...draft.toJson(), 'id': 40, 'version': 1},
        );

        final result = await repository.create(draft);

        expect(result, isA<Created<HealthEvent>>());
        final request = adapter.requests.single;
        expect(request.headers['Idempotency-Key'], isNotEmpty);
        expect(request.body, draft.toJson());
        final cached = await repository.watchEvents().first;
        expect(cached.single.id, 40);
        expect(cached.single.hasFollowUp, isTrue);
      },
    );

    test(
      'offline: queues the record and caches a local copy with a negative id',
      () async {
        adapter.offline = true;

        final result = await repository.create(draft);

        final queued = result as Queued<HealthEvent>;
        expect(queued.localId.isPendingSync, isTrue);
        final cached = (await repository.watchEvents().first).single;
        expect(cached.id, queued.localId);
        expect(cached.description, 'Mastitis');
        expect(cached.nextDueDate, '2026-10-20');
      },
    );

    test('a refused create is an AppException and stores nothing', () async {
      adapter.responses['POST health-events'] = (400, null);

      await expectLater(repository.create(draft), failsWith<ValidationError>());
      expect(await repository.watchEvents().first, isEmpty);
    });
  });

  group('update', () {
    test('puts every field with If-Match and caches the answer', () async {
      adapter.responses['PUT health-events/5'] = (
        200,
        {...draft.toJson(), 'id': 5, 'version': 3},
      );

      final saved = await repository.update(5, draft);

      expect(saved.version, 3);
      final request = adapter.requests.single;
      expect(request.headers['If-Match'], '"2"');
      expect(request.body, draft.toJson());
      expect((await repository.watchEvents().first).single.version, 3);
    });

    test('a 412 caches the server copy and explains what differs', () async {
      adapter.responses['PUT health-events/5'] = (
        412,
        {
          'currentVersion': 4,
          'current': {
            ...draft.toJson(),
            'id': 5,
            'version': 4,
            'description': 'Mastitis severa',
          },
        },
      );

      try {
        await repository.update(5, draft);
        fail('expected a conflict');
      } on AppException catch (e) {
        final error = e.error as OutOfDateError;
        expect(error.currentVersion, 4);
        expect(error.differences.map((d) => d.key), ['description']);
      }
      final cached = (await repository.watchEvents().first).single;
      expect(cached.description, 'Mastitis severa');
      expect(cached.version, 4);
    });

    test('offline it fails with a network error', () async {
      adapter.offline = true;

      await expectLater(repository.update(5, draft), failsWith<NetworkError>());
    });
  });

  group('delete', () {
    test('sends If-Match and removes the row from the cache', () async {
      adapter.responses['PUT health-events/5'] = (
        200,
        {...draft.toJson(), 'id': 5, 'version': 3},
      );
      await repository.update(5, draft);
      adapter.responses['DELETE health-events/5'] = (204, null);

      await repository.delete(5, version: 3);

      expect(adapter.requests.last.headers['If-Match'], '"3"');
      expect(await repository.watchEvents().first, isEmpty);
    });

    test('a 412 keeps the record, with the server copy', () async {
      adapter.responses['DELETE health-events/5'] = (
        412,
        {
          'currentVersion': 6,
          'current': {...draft.toJson(), 'id': 5, 'version': 6},
        },
      );

      await expectLater(
        repository.delete(5, version: 3),
        failsWith<OutOfDateError>(),
      );
      expect((await repository.watchEvents().first).single.version, 6);
    });
  });
}
