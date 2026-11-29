// Feature context: cache-first sanitary data access.

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../../core/network/api_headers.dart';
import '../../core/network/app_error.dart';
import '../../core/network/conflicts.dart';
import '../../core/network/json_reader.dart';
import '../../core/outbox/offline_create.dart';
import '../../core/outbox/outbox.dart';
import '../domain/health_event.dart';
import '../domain/sanitary_repository.dart';
import 'sanitary_mappers.dart';

/// [SanitaryRepository] that reads the local database and talks to `health-events`.
class SanitaryRepositoryImpl implements SanitaryRepository {
  /// [queue] parks the creates made offline; the app passes the shared one that also starts a sync.
  SanitaryRepositoryImpl(this._dio, this._db, {OutboxQueue? queue})
    : _queue = queue ?? OutboxQueue(_db);

  final Dio _dio;
  final AppDatabase _db;
  final OutboxQueue _queue;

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

  Future<void> _store(HealthEvent event) => _db
      .into(_db.healthEvents)
      .insert(event.toCompanion(), mode: InsertMode.insertOrReplace);

  @override
  Future<CreateResult<HealthEvent>> create(HealthEventDraft draft) =>
      createOrQueue<HealthEvent>(
        dio: _dio,
        queue: _queue,
        kind: OutboxKinds.createHealthEvent,
        path: 'health-events',
        body: draft.toJson(),
        parse: healthEventFromJson,
        cacheCreated: _store,
        // The offline copy shows in the list under its negative id until the outbox sends it.
        cacheLocal: (localId, body) async =>
            _store(healthEventFromJson({...body, 'id': localId})),
      );

  @override
  Future<HealthEvent> update(int id, HealthEventDraft draft) async {
    final body = draft.toJson();
    final saved = await explainingConflict<HealthEvent>(
      () => guardApi(() async {
        final response = await _dio.put<Map<String, dynamic>>(
          'health-events/$id',
          data: body,
          options: ApiHeaders.ifMatch(draft.baseVersion),
        );
        return healthEventFromJson(response.data!);
      }),
      mine: body,
      keepServerCopy: (server) async => _store(healthEventFromJson(server)),
    );
    await _store(saved);
    return saved;
  }

  @override
  Future<void> delete(int id, {int? version}) async {
    await explainingConflict<void>(
      () => guardApi(
        () => _dio.delete<Object?>(
          'health-events/$id',
          options: ApiHeaders.ifMatch(version),
        ),
      ),
      mine: const {},
      keepServerCopy: (server) async => _store(healthEventFromJson(server)),
    );
    await (_db.delete(_db.healthEvents)..where((t) => t.id.equals(id))).go();
  }
}
