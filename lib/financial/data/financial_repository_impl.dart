// Feature context: cache-first financial data access.

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../../core/network/app_error.dart';
import '../../core/network/json_reader.dart';
import '../../core/session/session_reader.dart';
import '../../core/session/user_session.dart';
import '../domain/financial_record.dart';
import '../domain/financial_repository.dart';
import 'financial_mappers.dart';

/// [FinancialRepository] that reads the local database and refreshes it from `financial-records`.
class FinancialRepositoryImpl implements FinancialRepository {
  const FinancialRepositoryImpl(this._dio, this._db, this._session);

  final Dio _dio;
  final AppDatabase _db;
  final SessionReader _session;

  @override
  Stream<List<FinancialRecord>> watchRecords() =>
      (_db.select(_db.financialRecords)
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .watch()
          .map((rows) => [for (final row in rows) row.toDomain()]);

  @override
  Future<void> refresh() async {
    final session = _session();
    // The finance endpoints belong to the rancher: a veterinarian has no records.
    if (session == null || session.role != UserRole.rancher) return;
    final records = await guardApi(() async {
      final response = await _dio.get<Object?>('financial-records');
      return jsonList(response.data).map(financialRecordFromJson).toList();
    });
    final visible = FinancialScope.visible(records, session.userId);
    await _db.transaction(() async {
      // Rows below zero are records created offline that are still waiting to be sent.
      await (_db.delete(
        _db.financialRecords,
      )..where((t) => t.id.isBiggerOrEqualValue(0))).go();
      await _db.batch(
        (batch) => batch.insertAll(_db.financialRecords, [
          for (final record in visible) record.toCompanion(),
        ], mode: InsertMode.insertOrReplace),
      );
    });
  }
}
