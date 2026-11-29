import 'package:anitec_flutter/activities/data/activities_repository_impl.dart';
import 'package:anitec_flutter/activities/domain/activity.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/core/outbox/offline_create.dart';
import 'package:anitec_flutter/core/outbox/pending_sync.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/db.dart';
import '../support/fakes.dart';

void main() {
  late FakeAdapter adapter;
  late ActivitiesRepositoryImpl repository;

  const draft = ActivityDraft(
    ownerId: 7,
    veterinarianId: null,
    title: 'Vaccination',
    type: ActivityTypes.health,
    date: '2026-10-25',
    priority: ActivityPriorities.high,
    status: ActivityStatuses.pending,
    baseVersion: 2,
  );

  Matcher failsWith<T extends AppError>() =>
      throwsA(isA<AppException>().having((e) => e.error, 'error', isA<T>()));

  setUp(() {
    adapter = FakeAdapter({});
    repository = ActivitiesRepositoryImpl(
      fakeDio(adapter),
      memoryDb(),
      () => rancherSession,
    );
  });

  group('ActivityDraft', () {
    test('sends every field, owner and veterinarian included', () {
      expect(draft.toJson(), {
        'ownerId': 7,
        'veterinarianId': null,
        'title': 'Vaccination',
        'type': 'Sanitario',
        'date': '2026-10-25',
        'priority': 'Alta',
        'status': 'Pendiente',
      });
    });

    test(
      'toDraft keeps the record and its version, changing only what is asked',
      () {
        const activity = Activity(
          id: 3,
          ownerId: 7,
          veterinarianId: 9,
          title: 'Visit',
          type: ActivityTypes.vetVisit,
          date: '2026-10-25',
          priority: ActivityPriorities.medium,
          status: ActivityStatuses.scheduled,
          version: 4,
        );

        final attended = activity.toDraft(status: ActivityStatuses.completed);
        expect(attended.status, 'Completado');
        expect(attended.date, '2026-10-25');
        expect(attended.baseVersion, 4);
        expect(attended.veterinarianId, 9);

        final moved = activity.toDraft(date: '2026-11-02');
        expect(moved.date, '2026-11-02');
        expect(moved.status, 'Programado');
      },
    );
  });

  group('create', () {
    test(
      'online: posts to farm-events with an Idempotency-Key and caches it',
      () async {
        adapter.responses['POST farm-events'] = (
          201,
          {...draft.toJson(), 'id': 30, 'version': 1},
        );

        final result = await repository.create(draft);

        expect(result, isA<Created<Activity>>());
        final request = adapter.requests.single;
        expect(request.headers['Idempotency-Key'], isNotEmpty);
        expect(request.body, draft.toJson());
        expect((await repository.watchActivities().first).single.id, 30);
      },
    );

    test(
      'offline: queues it and caches a local copy with a negative id',
      () async {
        adapter.offline = true;

        final result = await repository.create(draft);

        final queued = result as Queued<Activity>;
        expect(queued.localId.isPendingSync, isTrue);
        final cached = (await repository.watchActivities().first).single;
        expect(cached.id, queued.localId);
        expect(cached.title, 'Vaccination');
        expect(cached.isOpen, isTrue);
      },
    );

    test('a refused create is an AppException and stores nothing', () async {
      adapter.responses['POST farm-events'] = (400, null);

      await expectLater(repository.create(draft), failsWith<ValidationError>());
      expect(await repository.watchActivities().first, isEmpty);
    });
  });

  group('update', () {
    test('puts every field with If-Match and caches the answer', () async {
      adapter.responses['PUT farm-events/5'] = (
        200,
        {...draft.toJson(), 'id': 5, 'version': 3, 'status': 'Completado'},
      );

      final saved = await repository.update(5, draft);

      expect(saved.isCompleted, isTrue);
      final request = adapter.requests.single;
      expect(request.headers['If-Match'], '"2"');
      expect(request.body, draft.toJson());
      expect((await repository.watchActivities().first).single.version, 3);
    });

    test('a 412 caches the server copy and explains what differs', () async {
      adapter.responses['PUT farm-events/5'] = (
        412,
        {
          'currentVersion': 4,
          'current': {
            ...draft.toJson(),
            'id': 5,
            'version': 4,
            'date': '2026-11-01',
          },
        },
      );

      try {
        await repository.update(5, draft);
        fail('expected a conflict');
      } on AppException catch (e) {
        final error = e.error as OutOfDateError;
        expect(error.currentVersion, 4);
        expect(error.differences.map((d) => d.key), ['date']);
      }
      final cached = (await repository.watchActivities().first).single;
      expect(cached.date, '2026-11-01');
      expect(cached.version, 4);
    });

    test('offline it fails with a network error', () async {
      adapter.offline = true;

      await expectLater(repository.update(5, draft), failsWith<NetworkError>());
    });
  });

  group('delete', () {
    test('sends If-Match and removes the row from the cache', () async {
      adapter.responses['PUT farm-events/5'] = (
        200,
        {...draft.toJson(), 'id': 5, 'version': 3},
      );
      await repository.update(5, draft);
      adapter.responses['DELETE farm-events/5'] = (204, null);

      await repository.delete(5, version: 3);

      expect(adapter.requests.last.headers['If-Match'], '"3"');
      expect(await repository.watchActivities().first, isEmpty);
    });
  });
}
