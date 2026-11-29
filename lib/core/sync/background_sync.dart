// Feature context: sending the offline queue while the app is closed (TS-007, US-031).

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';

import '../config/app_config.dart';
import '../database/app_database.dart';
import '../network/api_client.dart';
import '../session/session_store.dart';
import 'outbox_processor.dart';

/// Name under which the platform knows the sync task.
const backgroundSyncTask = 'anitec.outbox-sync';

/// Identifier of the periodic work, so it is registered once and can be cancelled.
const backgroundSyncPeriodic = 'anitec-outbox-sync-periodic';

/// Identifier of the one-off work started right after a change is queued.
const backgroundSyncSoon = 'anitec-outbox-sync-soon';

/// Sends what the user did without a connection, from a background isolate with no UI.
///
/// It reads the saved session itself, because nothing of the running app exists there, opens the
/// same local database, and runs the same [OutboxProcessor] as the foreground. Returns whether the
/// platform can consider the work done; `false` asks it to try again later with a backoff.
///
/// A refused token ends the session exactly as it does in the foreground: the saved session and the
/// local data are deleted, so nothing of one user stays for the next.
Future<bool> runBackgroundSync({
  SessionStore? store,
  AppDatabase? database,
  Dio Function(String token, void Function() onUnauthorized)? buildDio,
}) async {
  final sessions = store ?? SecureSessionStore();
  final session = await sessions.read();
  // Nobody is signed in, so there is nothing to send and nothing to retry.
  if (session == null) return true;

  final db = database ?? AppDatabase.open();
  var tokenRefused = false;
  void onUnauthorized() => tokenRefused = true;
  final dio = (buildDio ?? _apiClient)(session.token, onUnauthorized);
  try {
    final outcome = await OutboxProcessor(dio, db).run();
    if (outcome == SyncOutcome.stopped || tokenRefused) {
      await sessions.clear();
      await db.clearAll();
      return true;
    }
    return outcome == SyncOutcome.done;
  } catch (_) {
    // The database was busy or the work was interrupted: leave the queue as it is and try again.
    return false;
  } finally {
    // A database passed in belongs to the caller.
    if (database == null) await db.close();
  }
}

Dio _apiClient(String token, void Function() onUnauthorized) => createApiClient(
  baseUrl: AppConfig.apiBaseUrl,
  readToken: () => token,
  onUnauthorized: onUnauthorized,
);

/// Entry point the platform starts in a background isolate when a scheduled sync is due.
@pragma('vm:entry-point')
void backgroundSyncDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != backgroundSyncTask) return true;
    return runBackgroundSync();
  });
}

/// Asks the platform to run the sync when the app is not open.
abstract interface class BackgroundSyncScheduler {
  /// Keeps a sync running about every 15 minutes while there is a connection. Safe to call again.
  Future<void> start();

  /// Stops the periodic sync, for example after sign-out.
  Future<void> stop();

  /// Sends the queue as soon as there is a connection, even if the app has been closed by then.
  Future<void> syncSoon();
}

/// Does nothing. The default, so tests and platforms without background work need no plugin.
class NoBackgroundSync implements BackgroundSyncScheduler {
  const NoBackgroundSync();

  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> syncSoon() async {}
}

/// Android's WorkManager through the `workmanager` plugin.
class WorkmanagerSyncScheduler implements BackgroundSyncScheduler {
  WorkmanagerSyncScheduler([Workmanager? workmanager])
    : _workmanager = workmanager ?? Workmanager();

  final Workmanager _workmanager;

  static final _connected = Constraints(networkType: NetworkType.connected);

  /// Registers the dispatcher with the platform; call it once before [runApp].
  static Future<void> initialize() =>
      Workmanager().initialize(backgroundSyncDispatcher);

  @override
  Future<void> start() => _guard(
    () => _workmanager.registerPeriodicTask(
      backgroundSyncPeriodic,
      backgroundSyncTask,
      // 15 minutes is the shortest period the platform allows.
      frequency: const Duration(minutes: 15),
      // Not right away: the app is starting and opens the same database at this moment.
      initialDelay: const Duration(minutes: 15),
      constraints: _connected,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      backoffPolicy: BackoffPolicy.exponential,
      backoffPolicyDelay: const Duration(seconds: 30),
    ),
  );

  @override
  Future<void> stop() => _guard(() async {
    await _workmanager.cancelByUniqueName(backgroundSyncPeriodic);
    await _workmanager.cancelByUniqueName(backgroundSyncSoon);
  });

  @override
  Future<void> syncSoon() => _guard(
    () => _workmanager.registerOneOffTask(
      backgroundSyncSoon,
      backgroundSyncTask,
      constraints: _connected,
      // A change queued while a run is waiting is sent by that same run.
      existingWorkPolicy: ExistingWorkPolicy.keep,
      backoffPolicy: BackoffPolicy.exponential,
      backoffPolicyDelay: const Duration(seconds: 30),
    ),
  );

  /// Scheduling is a convenience on top of the foreground sync, so a platform error never reaches the user.
  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      debugPrint('Background sync scheduling failed: $error');
    }
  }
}
