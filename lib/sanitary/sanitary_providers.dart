// Feature context: sanitary dependency providers.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/network/network_providers.dart';
import '../core/sync/sync_providers.dart';
import 'data/sanitary_repository_impl.dart';
import 'domain/sanitary_repository.dart';

/// Sanitary repository: reads the local cache, refreshes it from the API and queues offline creates.
final sanitaryRepositoryProvider = Provider<SanitaryRepository>(
  (ref) => SanitaryRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(appDatabaseProvider),
    queue: ref.watch(outboxQueueProvider),
  ),
);
