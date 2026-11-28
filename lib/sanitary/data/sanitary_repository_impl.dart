// Feature context: cache-first sanitary data access.

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../../core/network/app_error.dart';
import '../../core/network/json_reader.dart';
import '../domain/health_event.dart';
import '../domain/sanitary_repository.dart';
import 'sanitary_mappers.dart';

/// [SanitaryRepository] that reads the local database and refreshes it from `health-events`.
class SanitaryRepositoryImpl implements SanitaryRepository {
  const SanitaryRepositoryImpl(this._dio, this._db);

  final Dio _dio;
  final AppDatabase _db;

  @override
  Stream<List<HealthEvent>> watchEvents() =>
      (_db.select(_db.healthEvents)
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .watch()
          .map((rows) => [for (final row in rows) row.toDomain()]);

  @override
  Future<void> refresh() async {
    final events = await guardApi(() async {
      final response = await _dio.get<Object?>('health-events');
      return jsonList(response.data).map(healthEventFromJson).toList();
    });
    final visibleAnimalIds = {
      for (final animal in await _db.select(_db.animals).get()) animal.id,
    };
    final visible = SanitaryScope.visibleEvents(events, visibleAnimalIds);
    await _db.transaction(() async {
      // Rows below zero are records created offline that are still waiting to be sent.
      await (_db.delete(
        _db.healthEvents,
      )..where((t) => t.id.isBiggerOrEqualValue(0))).go();
      await _db.batch(
        (batch) => batch.insertAll(_db.healthEvents, [
          for (final event in visible) event.toCompanion(),
        ], mode: InsertMode.insertOrReplace),
      );
    });
  }
}
