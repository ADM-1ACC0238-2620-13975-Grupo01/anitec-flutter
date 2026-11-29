import 'package:anitec_flutter/core/database/app_database.dart';
import 'package:anitec_flutter/core/network/api_client.dart';
import 'package:anitec_flutter/core/outbox/outbox.dart';
import 'package:anitec_flutter/core/session/session_controller.dart';
import 'package:anitec_flutter/core/sync/background_sync.dart';
import 'package:anitec_flutter/core/sync/background_sync_providers.dart';
import 'package:anitec_flutter/core/sync/sync_providers.dart';
import 'package:anitec_flutter/core/sync/outbox_processor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/db.dart';
import '../support/fakes.dart';

/// Records what the app asks the platform to schedule.
class RecordingScheduler implements BackgroundSyncScheduler {
  final calls = <String>[];

  @override
  Future<void> start() async => calls.add('start');

  @override
  Future<void> stop() async => calls.add('stop');

  @override
  Future<void> syncSoon() async => calls.add('syncSoon');
}

/// Session that ends or starts as the test decides.
class _TestSession extends SessionController {
  _TestSession(this.first);

  final SessionState first;

  @override
  SessionState build() => first;

  void set(SessionState next) => state = next;
}

void main() {
  late FakeAdapter adapter;
  late AppDatabase db;
  late InMemorySessionStore store;
  late OutboxQueue queue;

  Dio dioFor(String token, void Function() onUnauthorized) => createApiClient(
    baseUrl: 'http://localhost/api/v1/',
    readToken: () => token,
    onUnauthorized: onUnauthorized,
    adapter: adapter,
  );

  Future<bool> run() =>
      runBackgroundSync(store: store, database: db, buildDio: dioFor);

  setUp(() {
    adapter = FakeAdapter({});
    db = memoryDb();
    store = InMemorySessionStore(rancherSession);
    queue = OutboxQueue(db);
  });

  Future<void> queueAnimal() async {
    await queue.enqueue(
      kind: OutboxKinds.createAnimal,
      body: {'tag': 'A-1', 'name': 'Luna', 'status': 'Saludable', 'herdId': 1},
      idempotencyKey: 'key-1',
    );
  }

  group('runBackgroundSync', () {
    test('does nothing when nobody is signed in', () async {
      store.session = null;
      await queueAnimal();

      expect(await run(), isTrue);
      expect(adapter.requests, isEmpty);
      expect(await queue.watchAll().first, hasLength(1));
    });

    test('sends the queued change with the saved token and key', () async {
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

      expect(await run(), isTrue);

      expect(adapter.requests.single.headers['Idempotency-Key'], 'key-1');
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer ${rancherSession.token}',
      );
      expect(await queue.watchAll().first, isEmpty);
    });

    test('asks to be retried while there is no connection', () async {
      await queueAnimal();
      adapter.offline = true;

      expect(await run(), isFalse);
      expect(await queue.watchAll().first, hasLength(1));
      expect(store.session, isNotNull);
    });

    test('a refused token ends the session and clears the device', () async {
      await queueAnimal();
      adapter.responses['POST animals'] = (401, null);

      expect(await run(), isTrue);

      expect(store.session, isNull);
      expect(await queue.watchAll().first, isEmpty);
    });

    test('an empty queue is done without any request', () async {
      expect(await run(), isTrue);
      expect(adapter.requests, isEmpty);
    });
  });

  group('background sync scheduling', () {
    late RecordingScheduler scheduler;

    ProviderContainer containerWith(
      SessionState state, {
      List<Override> extra = const [],
    }) {
      scheduler = RecordingScheduler();
      final container = ProviderContainer(
        overrides: [
          backgroundSyncSchedulerProvider.overrideWithValue(scheduler),
          sessionControllerProvider.overrideWith(() => _TestSession(state)),
          ...extra,
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('starts when somebody is signed in and stops after sign-out', () {
      final container = containerWith(SignedIn(rancherSession));
      container.read(backgroundSyncProvider);
      expect(scheduler.calls, ['start']);

      (container.read(sessionControllerProvider.notifier) as _TestSession).set(
        const SignedOut(),
      );
      expect(scheduler.calls, ['start', 'stop']);
    });

    test('waits while the stored session is still being read', () {
      final container = containerWith(const SessionLoading());
      container.read(backgroundSyncProvider);
      expect(scheduler.calls, isEmpty);
    });

    test('queueing a change also asks the platform to send it soon', () async {
      final idle = MockOutboxProcessor();
      when(idle.run).thenAnswer((_) async => SyncOutcome.done);
      final container = containerWith(
        SignedIn(rancherSession),
        extra: [
          appDatabaseProvider.overrideWithValue(db),
          connectivityProvider.overrideWith((ref) => Stream.value(false)),
          outboxProcessorProvider.overrideWithValue(idle),
        ],
      );

      await container
          .read(outboxQueueProvider)
          .enqueue(
            kind: OutboxKinds.createAnimal,
            body: {'tag': 'B'},
            idempotencyKey: 'k',
          );

      expect(scheduler.calls, contains('syncSoon'));
    });
  });
}
