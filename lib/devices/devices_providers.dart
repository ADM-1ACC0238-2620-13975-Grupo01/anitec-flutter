// Feature context: devices dependency providers.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/network/network_providers.dart';
import '../livestock/domain/livestock.dart';
import '../livestock/livestock_providers.dart';
import 'data/devices_repository_impl.dart';
import 'domain/device.dart';
import 'domain/devices_repository.dart';

/// Devices repository: reads the local cache and refreshes it from the API.
final devicesRepositoryProvider = Provider<DevicesRepository>(
  (ref) => DevicesRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(appDatabaseProvider),
  ),
);

/// The cached devices the user may see, by name.
final devicesProvider = StreamProvider.autoDispose<List<Device>>(
  (ref) => ref.watch(devicesRepositoryProvider).watchDevices(),
);

/// The farms the user may see, to name where a device is and to pick one in the form.
final deviceHerdsProvider = StreamProvider.autoDispose<List<Herd>>(
  (ref) => ref.watch(livestockRepositoryProvider).watchHerds(),
);

/// The animals the user may see, for the same reason.
final deviceAnimalsProvider = StreamProvider.autoDispose<List<Animal>>(
  (ref) => ref.watch(livestockRepositoryProvider).watchAnimals(),
);
