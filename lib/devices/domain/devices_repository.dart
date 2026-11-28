// Feature context: IoT devices data access contract.

import 'device.dart';

/// Devices the signed-in user may see, read from the local cache.
abstract interface class DevicesRepository {
  /// Cached devices with their latest reading.
  Stream<List<Device>> watchDevices();

  /// Replaces the cached devices with the ones attached to a farm or animal the user can see. Run it
  /// after the livestock refresh. Failures surface as `AppException`.
  Future<void> refresh();
}
