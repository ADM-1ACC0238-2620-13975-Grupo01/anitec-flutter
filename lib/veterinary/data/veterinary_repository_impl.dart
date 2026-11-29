// Feature context: cache-first veterinarian clients data access.

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../../core/network/app_error.dart';
import '../../core/network/json_reader.dart';
import '../../core/session/session_reader.dart';
import '../../core/session/user_session.dart';
import '../domain/available_rancher.dart';
import '../domain/vet_client.dart';
import '../domain/veterinary_repository.dart';
import 'veterinary_mappers.dart';

/// [VeterinaryRepository] that reads the local database and refreshes it from
/// `veterinarian/{id}/clients`.
class VeterinaryRepositoryImpl implements VeterinaryRepository {
  const VeterinaryRepositoryImpl(this._dio, this._db, this._session);

  final Dio _dio;
  final AppDatabase _db;
  final SessionReader _session;

  @override
  Stream<List<VetClient>> watchClients() =>
      (_db.select(_db.clients)
            ..orderBy([(t) => OrderingTerm.asc(t.rancherName)]))
          .watch()
          .map((rows) => [for (final row in rows) row.toDomain()]);

  /// The signed-in veterinarian, or an `UnauthorizedError` when there is none or the user is a rancher.
  UserSession _veterinarian() {
    final session = _session();
    if (session == null || session.role != UserRole.veterinarian) {
      throw const AppException(UnauthorizedError());
    }
    return session;
  }

  @override
  Future<void> refresh() async {
    final session = _session();
    if (session == null || session.role != UserRole.veterinarian) return;
    final clients = await guardApi(() async {
      final response = await _dio.get<Object?>(
        'veterinarian/${session.userId}/clients',
      );
      return jsonList(response.data).map(vetClientFromJson).toList();
    });
    await _db.transaction(() async {
      await _db.delete(_db.clients).go();
      await _db.batch(
        (batch) => batch.insertAll(_db.clients, [
          for (final client in clients) client.toCompanion(),
        ], mode: InsertMode.insertOrReplace),
      );
    });
  }

  @override
  Future<List<AvailableRancher>> availableRanchers() async {
    final session = _veterinarian();
    return guardApi(() async {
      final response = await _dio.get<Object?>(
        'veterinarian/${session.userId}/available-ranchers',
      );
      return jsonList(response.data).map(availableRancherFromJson).toList();
    });
  }

  @override
  Future<void> addClient(int rancherId) async {
    final session = _veterinarian();
    await guardApi(
      () => _dio.post<Object?>(
        'veterinarian/${session.userId}/clients/$rancherId',
      ),
    );
    // The request is pending until the rancher accepts: the list now shows it.
    await refresh();
  }

  @override
  Future<void> removeClient(int rancherId) async {
    final session = _veterinarian();
    await guardApi(
      () => _dio.delete<Object?>(
        'veterinarian/${session.userId}/clients/$rancherId',
      ),
    );
    await (_db.delete(
      _db.clients,
    )..where((t) => t.rancherId.equals(rancherId))).go();
  }
}
