// Feature context: IoT device domain data.

/// An IoT device attached to a farm or an animal, with its latest reading.
class Device {
  const Device({
    required this.id,
    required this.name,
    required this.type,
    required this.serialNumber,
    required this.status,
    this.herdId,
    this.animalId,
    this.reading,
    this.readingCount = 0,
  });

  final int id;
  final String name;

  /// Raw API text; see [DeviceTypes].
  final String type;
  final String serialNumber;

  /// Raw API text; see [DeviceStatuses].
  final String status;
  final int? herdId;
  final int? animalId;

  /// Latest reading, or null when the device never reported.
  final DeviceReading? reading;
  final int readingCount;
}

/// One value a device reported.
class DeviceReading {
  const DeviceReading({
    required this.type,
    required this.value,
    required this.unit,
    required this.recordedAt,
  });

  final String type;
  final double value;
  final String unit;

  /// ISO timestamp.
  final String recordedAt;
}

/// Device types as the API stores them.
abstract final class DeviceTypes {
  static const all = [
    'Scale',
    'SmartCollar',
    'RFIDTag',
    'ThermalCamera',
    'WeatherStation',
    'EnvironmentalSensor',
  ];
}

/// Device statuses as the API stores them.
abstract final class DeviceStatuses {
  static const online = 'Online';
  static const maintenance = 'Maintenance';
  static const offline = 'Offline';
  static const all = [online, maintenance, offline];
}

/// Client-side visibility rules for devices.
abstract final class DeviceScope {
  /// The API returns every device, so keep the ones attached to a herd or an animal the user can see.
  static List<Device> visible(
    List<Device> devices,
    Set<int> herdIds,
    Set<int> animalIds,
  ) => devices
      .where(
        (d) =>
            (d.herdId != null && herdIds.contains(d.herdId)) ||
            (d.animalId != null && animalIds.contains(d.animalId)),
      )
      .toList();
}
