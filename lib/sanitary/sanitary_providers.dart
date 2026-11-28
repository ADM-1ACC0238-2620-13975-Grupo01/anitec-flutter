// Feature context: sanitary dependency providers.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/network/network_providers.dart';
import 'data/sanitary_repository_impl.dart';
import 'domain/sanitary_repository.dart';

/// Sanitary repository: reads the local cache and refreshes it from the API.
final sanitaryRepositoryProvider = Provider<SanitaryRepository>(
  (ref) => SanitaryRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(appDatabaseProvider),
  ),
);
