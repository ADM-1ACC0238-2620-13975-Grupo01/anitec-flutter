// Synchronization coordinator for queue changes, restored connectivity, startup work, and manual retries (US-031).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../session/session_providers.dart';
import 'outbox_processor.dart';
import 'sync_providers.dart';

/// What the sync banner shows.
class SyncState {
  const SyncState({this.pending = 0, this.failed = 0, this.syncing = false});

  /// Changes still to be sent.
  final int pending;

  /// Changes the server refused; the user can retry or discard them.
  final int failed;
  final bool syncing;

  /// Changes that exist only on this device.
  int get unsynced => pending + failed;

  SyncState copyWith({int? pending, int? failed, bool? syncing}) => SyncState(
    pending: pending ?? this.pending,
    failed: failed ?? this.failed,
    syncing: syncing ?? this.syncing,
  );
}

/// Sync of the outbox: it runs when a change is queued, when the app starts with changes waiting, when
/// the connection comes back, and when the user asks. After a failed run it tries again in 30 seconds.
final syncControllerProvider = NotifierProvider<SyncController, SyncState>(
  SyncController.new,
);

class SyncController extends Notifier<SyncState> {
  static const retryDelay = Duration(seconds: 30);

  Timer? _retry;
  bool _running = false;

  @override
  SyncState build() {
    final subscription = ref
        .watch(appDatabaseProvider)
        .select(ref.watch(appDatabaseProvider).pendingOperations)
        .watch()
        .listen((rows) {
          if (!ref.mounted) return;
          state = state.copyWith(
            pending: rows.where((row) => !row.failed).length,
            failed: rows.where((row) => row.failed).length,
          );
        });
    ref.onDispose(() {
      subscription.cancel();
      _retry?.cancel();
    });
    // The connection came back: send what waited.
    ref.listen(connectivityProvider, (_, next) {
      if (next.value == true) syncNow();
    });
    // The app started with changes waiting from a previous run.
    Future.microtask(syncNow);
    return const SyncState();
  }

  /// Sends the pending changes now. A run that is already going is not started twice.
  Future<void> syncNow() async {
    if (_running || !ref.mounted) return;
    if (ref.read(sessionReaderProvider)() == null) return;
    _running = true;
    _retry?.cancel();
    state = state.copyWith(syncing: true);
    try {
      final outcome = await ref.read(outboxProcessorProvider).run();
      if (outcome == SyncOutcome.retry && ref.mounted) {
        _retry = Timer(retryDelay, syncNow);
      }
    } finally {
      _running = false;
      if (ref.mounted) state = state.copyWith(syncing: false);
    }
  }

  /// Puts the refused changes back in the queue and sends them.
  Future<void> retryFailed() async {
    await ref.read(outboxProcessorProvider).retryFailed();
    await syncNow();
  }

  /// Gives up on the refused changes and removes the records they had created.
  Future<void> discardFailed() =>
      ref.read(outboxProcessorProvider).discardFailed();
}
