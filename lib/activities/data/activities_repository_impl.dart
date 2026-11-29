// Feature context: cache-first activity data access.

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../../core/network/api_headers.dart';
import '../../core/network/app_error.dart';
import '../../core/network/conflicts.dart';
import '../../core/network/json_reader.dart';
import '../../core/outbox/offline_create.dart';
import '../../core/outbox/outbox.dart';
import '../../core/session/session_reader.dart';
import '../../veterinary/data/veterinary_mappers.dart';
import '../../veterinary/domain/vet_client.dart';
import '../domain/activities_repository.dart';
import '../domain/activity.dart';
import 'activities_mappers.dart';

/// [ActivitiesRepository] that reads the local database and refreshes it from `farm-events`
/// (the route is not `farm-activities`).
class ActivitiesRepositoryImpl implements ActivitiesRepository {
  /// [queue] parks the creates made offline; the app passes the shared one that also starts a sync.
  ActivitiesRepositoryImpl(
    this._dio,
    this._db,
    this._session, {
    OutboxQueue? queue,
  }) : _queue = queue ?? OutboxQueue(_db);

  final Dio _dio;
  final AppDatabase _db;
  final SessionReader _session;
  final OutboxQueue _queue;

  @override
  Stream<List<Activity>> watchActivities() =>
      (_db.select(_db.activities)..orderBy([(t) => OrderingTerm.asc(t.date)]))
          .watch()
          .map((rows) => [for (final row in rows) row.toDomain()]);

  @override
  Future<void> refresh() async {
    final session = _session();
    if (session == null) return;
    final clients = acceptedRancherIds([
      for (final row in await _db.select(_db.clients).get()) row.toDomain(),
    ]);
    final activities = await guardApi(() async {
      final response = await _dio.get<Object?>('farm-events');
      return jsonList(response.data).map(activityFromJson).toList();
    });
    final visible = ActivityScope.visible(
      activities,
      session.role,
      session.userId,
      clients,
    );
    await _db.transaction(() async {
      // Rows below zero are activities created offline that are still waiting to be sent.
      await (_db.delete(
        _db.activities,
      )..where((t) => t.id.isBiggerOrEqualValue(0))).go();
      await _db.batch(
        (batch) => batch.insertAll(_db.activities, [
          for (final activity in visible) activity.toCompanion(),
        ], mode: InsertMode.insertOrReplace),
      );
    });
  }

  Future<void> _store(Activity activity) => _db
      .into(_db.activities)
      .insert(activity.toCompanion(), mode: InsertMode.insertOrReplace);

  @override
  Future<CreateResult<Activity>> create(ActivityDraft draft) =>
      createOrQueue<Activity>(
        dio: _dio,
        queue: _queue,
        kind: OutboxKinds.createActivity,
        path: 'farm-events',
        body: draft.toJson(),
        parse: activityFromJson,
        cacheCreated: _store,
        // The offline copy shows in the list under its negative id until the outbox sends it.
        cacheLocal: (localId, body) async =>
            _store(activityFromJson({...body, 'id': localId})),
      );

  @override
  Future<Activity> update(int id, ActivityDraft draft) async {
    final body = draft.toJson();
    final saved = await explainingConflict<Activity>(
      () => guardApi(() async {
        final response = await _dio.put<Map<String, dynamic>>(
          'farm-events/$id',
          data: body,
          options: ApiHeaders.ifMatch(draft.baseVersion),
        );
        return activityFromJson(response.data!);
      }),
      mine: body,
      keepServerCopy: (server) async => _store(activityFromJson(server)),
    );
    await _store(saved);
    return saved;
  }

  @override
  Future<void> delete(int id, {int? version}) async {
    await explainingConflict<void>(
      () => guardApi(
        () => _dio.delete<Object?>(
          'farm-events/$id',
          options: ApiHeaders.ifMatch(version),
        ),
      ),
      mine: const {},
      keepServerCopy: (server) async => _store(activityFromJson(server)),
    );
    await (_db.delete(_db.activities)..where((t) => t.id.equals(id))).go();
  }
}
