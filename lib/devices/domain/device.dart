// IoT model enforces exclusive farm-or-animal placement and keeps the most recent telemetry reading.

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

/// Values of a device before it is saved; the server assigns the id. A device belongs to a farm or to
/// an animal, never both.
class DeviceDraft {
  const DeviceDraft({
    required this.name,
    required this.type,
    required this.serialNumber,
    required this.status,
    this.herdId,
    this.animalId,
  }) : assert(
         herdId == null || animalId == null,
         'A device belongs to a farm or an animal, not both.',
       );

  final String name;
  final String type;
  final String serialNumber;
  final String status;
  final int? herdId;
  final int? animalId;

  /// Body of `POST` and `PUT devices`. The server rejects a missing field, so all are sent; the one
  /// that does not apply is null.
  Map<String, dynamic> toJson() => {
    'name': name.trim(),
    'type': type,
    'serialNumber': serialNumber.trim(),
    'status': status,
    'herdId': herdId,
    'animalId': animalId,
  };
}

/// Device types as the API stores them. The web once wrote translated labels, so [normalize] maps those
/// back to the canonical value.
abstract final class DeviceTypes {
  static const scale = 'Scale';
  static const smartCollar = 'SmartCollar';
  static const rfidTag = 'RFIDTag';
  static const thermalCamera = 'ThermalCamera';
  static const weatherStation = 'WeatherStation';
  static const environmentalSensor = 'EnvironmentalSensor';
  static const all = [
    scale,
    smartCollar,
    rfidTag,
    thermalCamera,
    weatherStation,
    environmentalSensor,
  ];

  static const _aliases = {
    'balanza': scale,
    'collar inteligente': smartCollar,
    'smart collar': smartCollar,
    'collar': smartCollar,
    'camara termica': thermalCamera,
    'cámara térmica': thermalCamera,
    'thermal camera': thermalCamera,
    'arete de identificacion': rfidTag,
    'arete de identificación': rfidTag,
    'identification ear tag': rfidTag,
    'estacion meteorologica': weatherStation,
    'estación meteorológica': weatherStation,
    'weather station': weatherStation,
    'sensor ambiental': environmentalSensor,
    'environmental sensor': environmentalSensor,
  };

  /// The canonical type of [value]; text that is not known is returned unchanged.
  static String normalize(String value) =>
      all.where((t) => t.toLowerCase() == value.toLowerCase()).firstOrNull ??
      _aliases[value.trim().toLowerCase()] ??
      value;
}

/// Device statuses as the API stores them; [normalize] maps older Spanish or English labels back.
abstract final class DeviceStatuses {
  static const online = 'Online';
  static const maintenance = 'Maintenance';
  static const offline = 'Offline';
  static const all = [online, maintenance, offline];

  static const _aliases = {
    'activo': online,
    'active': online,
    'mantenimiento': maintenance,
    'inactivo': offline,
    'inactive': offline,
  };

  /// The canonical status of [value]; text that is not known is returned unchanged.
  static String normalize(String value) =>
      all.where((s) => s.toLowerCase() == value.toLowerCase()).firstOrNull ??
      _aliases[value.trim().toLowerCase()] ??
      value;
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
