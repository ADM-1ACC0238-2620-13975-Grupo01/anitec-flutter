// Feature context: starting and stopping the background sync with the session (TS-007, US-031).

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../session/session_controller.dart';
import 'background_sync.dart';

/// Scheduler of the sync that runs while the app is closed. `main` replaces it with the real one.
final backgroundSyncSchedulerProvider = Provider<BackgroundSyncScheduler>(
  (ref) => const NoBackgroundSync(),
);

/// Keeps the background sync scheduled exactly while somebody is signed in. Watch it once from the
/// root widget.
final backgroundSyncProvider = Provider<void>((ref) {
  final scheduler = ref.watch(backgroundSyncSchedulerProvider);
  void follow(SessionState state) {
    switch (state) {
      case SignedIn():
        scheduler.start();
      case SignedOut():
        scheduler.stop();
      case SessionLoading():
        break;
    }
  }

  follow(ref.read(sessionControllerProvider));
  ref.listen(sessionControllerProvider, (_, next) => follow(next));
});
