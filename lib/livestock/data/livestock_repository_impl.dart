// Feature context: cache-first livestock data access.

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
import '../domain/livestock.dart';
import '../domain/livestock_drafts.dart';
import '../domain/livestock_repository.dart';
import 'livestock_mappers.dart';

/// [LivestockRepository] that reads the local database and refreshes it from `herds`, `corrals` and
/// `animals`. The requests go one after the other: the hosted database allows few connections.
class LivestockRepositoryImpl implements LivestockRepository {
  /// [queue] parks the animals created offline; without one a queue over [_db] is used, with no sync
  /// trigger.
  LivestockRepositoryImpl(
    this._dio,
    this._db,
    this._session, [
    OutboxQueue? queue,
  ]) : _queue = queue ?? OutboxQueue(_db);

  final Dio _dio;
  final AppDatabase _db;
  final SessionReader _session;
  final OutboxQueue _queue;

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

  // --- farms ---

  @override
  Future<Herd> createHerd(HerdDraft draft) async {
    final herd = await guardApi(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        'herds',
        data: draft.toJson(),
      );
      return herdFromJson(response.data!);
    });
    await _db.into(_db.herds).insertOnConflictUpdate(herd.toCompanion());
    return herd;
  }

  @override
  Future<Herd> updateHerd(int id, HerdDraft draft) async {
    final herd = await guardApi(() async {
      final response = await _dio.put<Map<String, dynamic>>(
        'herds/$id',
        data: draft.toJson(),
      );
      return herdFromJson(response.data!);
    });
    await _db.into(_db.herds).insertOnConflictUpdate(herd.toCompanion());
    return herd;
  }

  @override
  Future<void> deleteHerd(int id) async {
    await guardApi(() => _dio.delete<Object?>('herds/$id'));
    await (_db.delete(_db.herds)..where((t) => t.id.equals(id))).go();
  }

  // --- corrals ---

  @override
  Future<Corral> createCorral(CorralDraft draft) async {
    final corral = await guardApi(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        'corrals',
        data: draft.toJson(),
      );
      return corralFromJson(response.data!);
    });
    await _db.into(_db.corrals).insertOnConflictUpdate(corral.toCompanion());
    return corral;
  }

  @override
  Future<Corral> updateCorral(int id, CorralDraft draft) async {
    final corral = await guardApi(() async {
      final response = await _dio.put<Map<String, dynamic>>(
        'corrals/$id',
        data: draft.toJson(),
      );
      return corralFromJson(response.data!);
    });
    await _db.into(_db.corrals).insertOnConflictUpdate(corral.toCompanion());
    return corral;
  }

  @override
  Future<void> deleteCorral(int id) async {
    await guardApi(() => _dio.delete<Object?>('corrals/$id'));
    await _db.transaction(() async {
      await (_db.delete(_db.corrals)..where((t) => t.id.equals(id))).go();
      await (_db.update(_db.animals)..where((t) => t.corralId.equals(id)))
          .write(const AnimalsCompanion(corralId: Value(null)));
    });
  }

  // --- animals ---

  @override
  Future<CreateResult<Animal>> createAnimal(
    AnimalDraft draft,
  ) => createOrQueue<Animal>(
    dio: _dio,
    queue: _queue,
    kind: OutboxKinds.createAnimal,
    path: 'animals',
    body: draft.toJson(),
    parse: animalFromJson,
    cacheCreated: _cacheAnimal,
    // The local copy is what the form sent, under the negative id of the queue.
    cacheLocal: (localId, body) =>
        _cacheAnimal(animalFromJson({...body, 'id': localId})),
  );

  @override
  Future<Animal> updateAnimal(
    int id,
    AnimalDraft draft,
    int baseVersion,
  ) async {
    final body = draft.toJson();
    final animal = await explainingConflict(
      () => guardApi(() async {
        final response = await _dio.put<Map<String, dynamic>>(
          'animals/$id',
          data: body,
          options: ApiHeaders.ifMatch(baseVersion),
        );
        return animalFromJson(response.data!);
      }),
      mine: body,
      keepServerCopy: _cacheServerCopy,
    );
    await _cacheAnimal(animal);
    return animal;
  }

  @override
  Future<void> deleteAnimal(int id, int version) async {
    await explainingConflict(
      () => guardApi(
        () => _dio.delete<Object?>(
          'animals/$id',
          options: ApiHeaders.ifMatch(version),
        ),
      ),
      mine: const {},
      keepServerCopy: _cacheServerCopy,
    );
    await _removeAnimals([id]);
  }

  @override
  Future<List<Animal>> createAnimalBatch(AnimalBatchDraft draft) async {
    final created = await guardApi(() async {
      final response = await _dio.post<Object?>(
        'animals/bulk',
        data: draft.toJson(),
      );
      return jsonList(response.data).map(animalFromJson).toList();
    });
    await _cacheAnimals(created);
    return created;
  }

  @override
  Future<Animal> updateAnimalStatus(int id, String status, int version) async {
    final body = {'status': status};
    final animal = await explainingConflict(
      () => guardApi(() async {
        final response = await _dio.patch<Map<String, dynamic>>(
          'animals/$id/status',
          data: body,
          options: ApiHeaders.ifMatch(version),
        );
        return animalFromJson(response.data!);
      }),
      mine: body,
      keepServerCopy: _cacheServerCopy,
    );
    await _cacheAnimal(animal);
    return animal;
  }

  @override
  Future<List<Animal>> updateAnimalsStatus(List<int> ids, String status) async {
    final updated = await guardApi(() async {
      final response = await _dio.patch<Object?>(
        'animals/bulk-status',
        data: {'animalIds': ids, 'status': status},
      );
      return jsonList(response.data).map(animalFromJson).toList();
    });
    await _cacheAnimals(updated);
    return updated;
  }

  @override
  Future<void> deleteAnimals(List<int> ids) async {
    // The API reads the ids from the body of the DELETE.
    await guardApi(
      () => _dio.delete<Object?>('animals/bulk', data: {'animalIds': ids}),
    );
    await _removeAnimals(ids);
  }

  @override
  Future<String> uploadAnimalImage(
    List<int> bytes, {
    String filename = 'animal.jpg',
  }) => guardApi(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      'animals/upload-image',
      data: FormData.fromMap({
        'file': MultipartFile.fromBytes(
          bytes,
          filename: filename,
          contentType: DioMediaType('image', 'jpeg'),
        ),
      }),
    );
    return response.data!.stringOf('url');
  });

  Future<void> _cacheAnimal(Animal animal) => _db
      .into(_db.animals)
      .insert(animal.toCompanion(), mode: InsertMode.insertOrReplace);

  Future<void> _cacheAnimals(List<Animal> animals) => _db.batch(
    (batch) => batch.insertAll(_db.animals, [
      for (final animal in animals) animal.toCompanion(),
    ], mode: InsertMode.insertOrReplace),
  );

  /// The server's copy of an animal that changed under an edit: the cache shows it from now on.
  Future<void> _cacheServerCopy(Map<String, dynamic> server) =>
      _cacheAnimal(animalFromJson(server));

  Future<void> _removeAnimals(List<int> ids) => _db.transaction(() async {
    await (_db.delete(_db.animals)..where((t) => t.id.isIn(ids))).go();
    // Their health records go with them on the server.
    await (_db.delete(
      _db.healthEvents,
    )..where((t) => t.animalId.isIn(ids))).go();
  });
}
