// Feature context: IoT devices data access contract.

import 'device.dart';

/// Devices the signed-in user may see, read from the local cache.
abstract interface class DevicesRepository {
  /// Cached devices with their latest reading.
  Stream<List<Device>> watchDevices();

  /// Replaces the cached devices with the ones attached to a farm or animal the user can see. Run it
  /// after the livestock refresh. Failures surface as `AppException`.
  Future<void> refresh();

  /// Creates a device and caches it. Online only: without a connection it fails with `AppException`.
  Future<Device> create(DeviceDraft draft);

  /// Saves an edit of device [id] and caches the answer, keeping its latest reading. Online only.
  Future<Device> update(int id, DeviceDraft draft);

  /// Deletes device [id] and drops it from the cache. Online only.
  Future<void> delete(int id);

  /// Every reading the device reported, newest first. Not cached: it needs a connection.
  Future<List<DeviceReading>> history(int deviceId);

  /// The newest reading, or null while the device has not reported any (the API answers 404 for that).
  Future<DeviceReading?> latestReading(int deviceId);
}
