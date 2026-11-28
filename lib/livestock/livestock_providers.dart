// Feature context: livestock dependency providers.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/network/network_providers.dart';
import '../core/session/session_providers.dart';
import 'data/livestock_repository_impl.dart';
import 'domain/livestock_repository.dart';

/// Livestock repository: reads the local cache and refreshes it from the API.
final livestockRepositoryProvider = Provider<LivestockRepository>(
  (ref) => LivestockRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(appDatabaseProvider),
    ref.watch(sessionReaderProvider),
  ),
);
