import 'dart:async';

import 'package:anitec_flutter/core/database/app_database.dart';
import 'package:anitec_flutter/core/outbox/outbox.dart';
import 'package:anitec_flutter/core/session/session_controller.dart';
import 'package:anitec_flutter/core/sync/outbox_processor.dart';
import 'package:anitec_flutter/core/sync/sync_controller.dart';
import 'package:anitec_flutter/core/sync/sync_providers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/db.dart';
import '../support/fakes.dart';

class MockOutboxProcessor extends Mock implements OutboxProcessor {}

void main() {
  late AppDatabase db;
  late MockOutboxProcessor processor;
  late StreamController<bool> connectivity;

  ProviderContainer containerFor({bool signedIn = true}) {
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        outboxProcessorProvider.overrideWithValue(processor),
        connectivityProvider.overrideWith((ref) => connectivity.stream),
        sessionControllerProvider.overrideWith(
          () => signedIn
              ? SignedInSessionController(rancherSession)
              : SignedOutController(),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  setUp(() {
    db = memoryDb();
    processor = MockOutboxProcessor();
    connectivity = StreamController<bool>.broadcast();
    addTearDown(connectivity.close);
    when(processor.run).thenAnswer((_) async => SyncOutcome.done);
    when(processor.retryFailed).thenAnswer((_) async {});
    when(processor.discardFailed).thenAnswer((_) async {});
  });

  test('sends what was waiting when the app starts', () async {
    final container = containerFor();
    container.listen(syncControllerProvider, (_, _) {});
    await settle();

    verify(processor.run).called(1);
  });

  test('counts pending and refused changes', () async {
    final container = containerFor();
    container.listen(syncControllerProvider, (_, _) {});
    final queue = OutboxQueue(db);
    await queue.enqueue(kind: OutboxKinds.createAnimal, body: {});
    await queue.enqueue(kind: OutboxKinds.createAnimal, body: {});
    await (db.update(db.pendingOperations)..where((t) => t.seq.equals(1)))
        .write(const PendingOperationsCompanion(failed: Value(true)));
    await settle();
    await settle();

    final state = container.read(syncControllerProvider);
    expect(state.pending, 1);
    expect(state.failed, 1);
    expect(state.unsynced, 2);
  });

  test('queueing a change asks for a send', () async {
    final container = containerFor();
    container.listen(syncControllerProvider, (_, _) {});
    await settle();
    clearInteractions(processor);

    await container
        .read(outboxQueueProvider)
        .enqueue(kind: OutboxKinds.createAnimal, body: {});
    await settle();

    verify(processor.run).called(1);
  });

  test('the connection coming back sends the changes', () async {
    final container = containerFor();
    container.listen(syncControllerProvider, (_, _) {});
    await settle();
    clearInteractions(processor);

    connectivity.add(false);
    await settle();
    verifyNever(processor.run);

    connectivity.add(true);
    await settle();
    verify(processor.run).called(1);
  });

  test('does not send when nobody is signed in', () async {
    final container = containerFor(signedIn: false);
    container.listen(syncControllerProvider, (_, _) {});
    await settle();

    verifyNever(processor.run);
  });

  test('two requests at once send only once', () async {
    final gate = Completer<SyncOutcome>();
    when(processor.run).thenAnswer((_) => gate.future);
    final container = containerFor();
    container.listen(syncControllerProvider, (_, _) {});
    await settle();

    final controller = container.read(syncControllerProvider.notifier);
    expect(container.read(syncControllerProvider).syncing, isTrue);
    final again = controller.syncNow();
    gate.complete(SyncOutcome.done);
    await again;
    await settle();

    verify(processor.run).called(1);
    expect(container.read(syncControllerProvider).syncing, isFalse);
  });

  test('retryFailed resets the refused changes and sends them', () async {
    final container = containerFor();
    container.listen(syncControllerProvider, (_, _) {});
    await settle();
    clearInteractions(processor);

    await container.read(syncControllerProvider.notifier).retryFailed();

    verifyInOrder([processor.retryFailed, processor.run]);
  });

  test('discardFailed gives up on the refused changes', () async {
    final container = containerFor();
    container.listen(syncControllerProvider, (_, _) {});

    await container.read(syncControllerProvider.notifier).discardFailed();

    verify(processor.discardFailed).called(1);
  });
}

/// A session controller that starts signed out.
class SignedOutController extends SessionController {
  @override
  SessionState build() => const SignedOut();
}
