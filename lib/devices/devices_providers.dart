// Feature context: devices dependency providers.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/network/network_providers.dart';
import 'data/devices_repository_impl.dart';
import 'domain/devices_repository.dart';

/// Devices repository: reads the local cache and refreshes it from the API.
final devicesRepositoryProvider = Provider<DevicesRepository>(
  (ref) => DevicesRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(appDatabaseProvider),
  ),
);
