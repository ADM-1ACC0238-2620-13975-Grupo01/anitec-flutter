// Feature context: conversions of devices between the API, the local database and the domain.

import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../../core/network/json_reader.dart';
import '../domain/device.dart';

/// Reads a device of the `devices` endpoint, without its readings.
Device deviceFromJson(Map<String, dynamic> json) => Device(
  id: json.intOf('id'),
  name: json.stringOf('name'),
  type: json.stringOf('type'),
  serialNumber: json.stringOf('serialNumber'),
  status: json.stringOf('status'),
  herdId: json.intOrNull('herdId'),
  animalId: json.intOrNull('animalId'),
);

/// A reading of `device-metrics` with the device it belongs to.
class DeviceMetric {
  const DeviceMetric(this.deviceId, this.reading);

  final int deviceId;
  final DeviceReading reading;
}

/// Reads a reading of `device-metrics` or `devices/{id}/metrics`.
DeviceMetric deviceMetricFromJson(Map<String, dynamic> json) => DeviceMetric(
  json.intOrNull('deviceId') ?? 0,
  DeviceReading(
    type: json.stringOf('type'),
    value: json.doubleOrNull('value') ?? 0,
    unit: json.stringOf('unit'),
    recordedAt: json.stringOf('recordedAt'),
  ),
);

/// Latest reading and number of readings per device id.
Map<int, (DeviceReading, int)> summarizeMetrics(List<DeviceMetric> metrics) {
  final byDevice = <int, List<DeviceReading>>{};
  for (final metric in metrics) {
    byDevice.putIfAbsent(metric.deviceId, () => []).add(metric.reading);
  }
  return {
    for (final entry in byDevice.entries)
      entry.key: (
        entry.value.reduce(
          (a, b) => b.recordedAt.compareTo(a.recordedAt) > 0 ? b : a,
        ),
        entry.value.length,
      ),
  };
}

extension DeviceRowMapper on DeviceRow {
  Device toDomain() => Device(
    id: id,
    name: name,
    type: type,
    serialNumber: serialNumber,
    status: status,
    herdId: herdId,
    animalId: animalId,
    readingCount: readingCount,
    reading: readingAt == null
        ? null
        : DeviceReading(
            type: readingType ?? '',
            value: readingValue ?? 0,
            unit: readingUnit ?? '',
            recordedAt: readingAt!,
          ),
  );
}

extension DeviceMapper on Device {
  DevicesCompanion toCompanion() => DevicesCompanion.insert(
    id: Value(id),
    name: Value(name),
    type: Value(type),
    serialNumber: Value(serialNumber),
    status: Value(status),
    herdId: Value(herdId),
    animalId: Value(animalId),
    readingType: Value(reading?.type),
    readingValue: Value(reading?.value),
    readingUnit: Value(reading?.unit),
    readingAt: Value(reading?.recordedAt),
    readingCount: Value(readingCount),
  );
}
