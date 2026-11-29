// Feature context: activities dependency providers.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/network/network_providers.dart';
import '../core/session/session_providers.dart';
import '../core/sync/sync_providers.dart';
import 'data/activities_repository_impl.dart';
import 'domain/activities_repository.dart';

/// Activities repository: reads the local cache, refreshes it from the API and queues offline creates.
final activitiesRepositoryProvider = Provider<ActivitiesRepository>(
  (ref) => ActivitiesRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(appDatabaseProvider),
    ref.watch(sessionReaderProvider),
    queue: ref.watch(outboxQueueProvider),
  ),
);
