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
}
