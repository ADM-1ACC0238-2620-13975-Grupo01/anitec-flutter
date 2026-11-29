// Feature context: providers of the local data flow (refresh, outbox and sync).

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../activities/activities_providers.dart';
import '../../devices/devices_providers.dart';
import '../../financial/financial_providers.dart';
import '../../livestock/livestock_providers.dart';
import '../../sanitary/sanitary_providers.dart';
import '../../veterinary/veterinary_providers.dart';
import '../database/app_database.dart';
import '../network/network_providers.dart';
import '../outbox/outbox.dart';
import '../session/session_providers.dart';
import 'background_sync_providers.dart';
import 'data_refresher.dart';
import 'outbox_processor.dart';
import 'sync_controller.dart';

/// Whether the device has a network connection. Tests replace it.
final connectivityProvider = StreamProvider<bool>(
  (ref) => Connectivity().onConnectivityChanged.map(
    (results) => !results.contains(ConnectivityResult.none),
  ),
);

/// Refreshes every cached module in dependency order.
final dataRefresherProvider = Provider<DataRefresher>(
  (ref) => DataRefresher(
    session: ref.watch(sessionReaderProvider),
    veterinary: ref.watch(veterinaryRepositoryProvider),
    livestock: ref.watch(livestockRepositoryProvider),
    sanitary: ref.watch(sanitaryRepositoryProvider),
    activities: ref.watch(activitiesRepositoryProvider),
    financial: ref.watch(financialRepositoryProvider),
    devices: ref.watch(devicesRepositoryProvider),
  ),
);

/// Sends the changes made offline.
final outboxProcessorProvider = Provider<OutboxProcessor>(
  (ref) =>
      OutboxProcessor(ref.watch(dioProvider), ref.watch(appDatabaseProvider)),
);

/// Queue where repositories park the changes made without a connection; each one asks for a send.
final outboxQueueProvider = Provider<OutboxQueue>(
  (ref) => OutboxQueue(
    ref.watch(appDatabaseProvider),
    onEnqueue: () {
      ref.read(syncControllerProvider.notifier).syncNow();
      // If the app is closed before the connection returns, the platform sends the change then.
      ref.read(backgroundSyncSchedulerProvider).syncSoon();
    },
  ),
);
