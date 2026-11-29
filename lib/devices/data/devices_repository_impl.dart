// Feature context: cache-first IoT devices data access.

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../../core/network/app_error.dart';
import '../../core/network/json_reader.dart';
import '../domain/device.dart';
import '../domain/devices_repository.dart';
import 'devices_mappers.dart';

/// [DevicesRepository] that reads the local database and refreshes it from `devices` and
/// `device-metrics`.
class DevicesRepositoryImpl implements DevicesRepository {
  const DevicesRepositoryImpl(this._dio, this._db);

  final Dio _dio;
  final AppDatabase _db;

  @override
  Stream<List<Device>> watchDevices() =>
      (_db.select(_db.devices)..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .watch()
          .map((rows) => [for (final row in rows) row.toDomain()]);

  @override
  Future<void> refresh() async {
    final (devices, metrics) = await guardApi(() async {
      final devices = jsonList((await _dio.get<Object?>('devices')).data)
          .map(deviceFromJson)
          .toList();
      final metrics = jsonList((await _dio.get<Object?>('device-metrics')).data)
          .map(deviceMetricFromJson)
          .toList();
      return (devices, metrics);
    });
    final herdIds = {
      for (final herd in await _db.select(_db.herds).get()) herd.id,
    };
    final animalIds = {
      for (final animal in await _db.select(_db.animals).get()) animal.id,
    };
    final summary = summarizeMetrics(metrics);
    final visible = [
      for (final device in DeviceScope.visible(devices, herdIds, animalIds))
        Device(
          id: device.id,
          name: device.name,
          type: device.type,
          serialNumber: device.serialNumber,
          status: device.status,
          herdId: device.herdId,
          animalId: device.animalId,
          reading: summary[device.id]?.$1,
          readingCount: summary[device.id]?.$2 ?? 0,
        ),
    ];
    await _db.transaction(() async {
      await _db.delete(_db.devices).go();
      await _db.batch(
        (batch) => batch.insertAll(_db.devices, [
          for (final device in visible) device.toCompanion(),
        ], mode: InsertMode.insertOrReplace),
      );
    });
  }

  @override
  Future<Device> create(DeviceDraft draft) async {
    final created = await guardApi(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        'devices',
        data: draft.toJson(),
      );
      return deviceFromJson(response.data!);
    });
    await _store(created);
    return created;
  }

  @override
  Future<Device> update(int id, DeviceDraft draft) async {
    final saved = await guardApi(() async {
      final response = await _dio.put<Map<String, dynamic>>(
        'devices/$id',
        data: draft.toJson(),
      );
      return deviceFromJson(response.data!);
    });
    // The answer carries no readings: keep the ones the cache holds for this device.
    final kept = await (_db.select(
      _db.devices,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    final device = Device(
      id: saved.id,
      name: saved.name,
      type: saved.type,
      serialNumber: saved.serialNumber,
      status: saved.status,
      herdId: saved.herdId,
      animalId: saved.animalId,
      reading: kept?.toDomain().reading,
      readingCount: kept?.readingCount ?? 0,
    );
    await _store(device);
    return device;
  }

  @override
  Future<void> delete(int id) async {
    await guardApi(() => _dio.delete<Object?>('devices/$id'));
    await (_db.delete(_db.devices)..where((t) => t.id.equals(id))).go();
  }

  @override
  Future<List<DeviceReading>> history(int deviceId) => guardApi(() async {
    final response = await _dio.get<Object?>('devices/$deviceId/metrics');
    final readings = [
      for (final json in jsonList(response.data))
        deviceMetricFromJson(json).reading,
    ];
    // Newest first; the timestamps are ISO text, so they sort as text.
    return readings..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
  });

  @override
  Future<DeviceReading?> latestReading(int deviceId) async {
    try {
      return await guardApi(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          'devices/$deviceId/latest-metric',
        );
        return deviceMetricFromJson(response.data!).reading;
      });
    } on AppException catch (e) {
      // The endpoint answers 404 both for a missing device and for one without readings; the device
      // is in the cache, so a 404 here only means "no readings yet".
      if (e.error is NotFoundError) return null;
      rethrow;
    }
  }

  Future<void> _store(Device device) => _db
      .into(_db.devices)
      .insert(device.toCompanion(), mode: InsertMode.insertOrReplace);
}
