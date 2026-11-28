// Feature context: cache-first livestock data access.

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../../core/network/app_error.dart';
import '../../core/network/json_reader.dart';
import '../../core/session/session_reader.dart';
import '../../veterinary/data/veterinary_mappers.dart';
import '../../veterinary/domain/vet_client.dart';
import '../domain/livestock.dart';
import '../domain/livestock_repository.dart';
import 'livestock_mappers.dart';

/// [LivestockRepository] that reads the local database and refreshes it from `herds`, `corrals` and
/// `animals`. The requests go one after the other: the hosted database allows few connections.
class LivestockRepositoryImpl implements LivestockRepository {
  const LivestockRepositoryImpl(this._dio, this._db, this._session);

  final Dio _dio;
  final AppDatabase _db;
  final SessionReader _session;

  @override
  Stream<List<Herd>> watchHerds() =>
      (_db.select(_db.herds)..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .watch()
          .map((rows) => [for (final row in rows) row.toDomain()]);

  @override
  Stream<List<Corral>> watchCorrals() =>
      (_db.select(_db.corrals)..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .watch()
          .map((rows) => [for (final row in rows) row.toDomain()]);

  @override
  Stream<List<Animal>> watchAnimals() =>
      (_db.select(_db.animals)..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .watch()
          .map((rows) => [for (final row in rows) row.toDomain()]);

  @override
  Future<void> refresh() async {
    final session = _session();
    if (session == null) return;
    final clients = acceptedRancherIds([
      for (final row in await _db.select(_db.clients).get()) row.toDomain(),
    ]);
    final (herds, corrals, animals) = await guardApi(() async {
      final herds = jsonList((await _dio.get<Object?>('herds')).data)
          .map(herdFromJson)
          .toList();
      final corrals = jsonList((await _dio.get<Object?>('corrals')).data)
          .map(corralFromJson)
          .toList();
      final animals = jsonList((await _dio.get<Object?>('animals')).data)
          .map(animalFromJson)
          .toList();
      return (herds, corrals, animals);
    });
    final visibleHerds = LivestockScope.visibleHerds(
      session.role,
      session.userId,
      clients,
      herds,
    );
    final visibleCorrals = LivestockScope.visibleCorrals(corrals, visibleHerds);
    final visibleAnimals = LivestockScope.visibleAnimals(animals, visibleHerds);
    await _db.transaction(() async {
      // Rows below zero are animals created offline that are still waiting to be sent.
      await _db.delete(_db.herds).go();
      await _db.delete(_db.corrals).go();
      await (_db.delete(
        _db.animals,
      )..where((t) => t.id.isBiggerOrEqualValue(0))).go();
      await _db.batch((batch) {
        batch.insertAll(_db.herds, [
          for (final h in visibleHerds) h.toCompanion(),
        ]);
        batch.insertAll(_db.corrals, [
          for (final c in visibleCorrals) c.toCompanion(),
        ]);
        batch.insertAll(_db.animals, [
          for (final a in visibleAnimals) a.toCompanion(),
        ], mode: InsertMode.insertOrReplace);
      });
    });
  }
}
