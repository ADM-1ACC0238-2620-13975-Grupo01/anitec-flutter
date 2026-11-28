// Feature context: veterinary dependency providers.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/network/network_providers.dart';
import '../core/session/session_providers.dart';
import 'data/veterinary_repository_impl.dart';
import 'domain/veterinary_repository.dart';

/// Veterinary repository: reads the cached clients and refreshes them from the API.
final veterinaryRepositoryProvider = Provider<VeterinaryRepository>(
  (ref) => VeterinaryRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(appDatabaseProvider),
    ref.watch(sessionReaderProvider),
  ),
);
