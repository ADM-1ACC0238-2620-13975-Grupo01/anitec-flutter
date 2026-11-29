// Feature context: cache-first financial data access.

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
import '../../core/session/user_session.dart';
import '../domain/financial_record.dart';
import '../domain/financial_repository.dart';
import 'financial_mappers.dart';

/// [FinancialRepository] that reads the local database and talks to `financial-records`.
class FinancialRepositoryImpl implements FinancialRepository {
  const FinancialRepositoryImpl(
    this._dio,
    this._db,
    this._session,
    this._queue,
  );

  final Dio _dio;
  final AppDatabase _db;
  final SessionReader _session;
  final OutboxQueue _queue;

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

  @override
  Future<CreateResult<FinancialRecord>> create(FinancialDraft draft) =>
      createOrQueue<FinancialRecord>(
        dio: _dio,
        queue: _queue,
        kind: OutboxKinds.createFinancialRecord,
        path: 'financial-records',
        body: draft.toJson(),
        parse: financialRecordFromJson,
        cacheCreated: _store,
        cacheLocal: (localId, body) => _store(
          FinancialRecord(
            id: localId,
            ownerId: (body['ownerId'] as num).toInt(),
            type: body['type'] as String,
            category: body['category'] as String,
            amount: (body['amount'] as num).toDouble(),
            date: body['date'] as String,
            description: body['description'] as String? ?? '',
          ),
        ),
      );

  @override
  Future<FinancialRecord> update(
    int id,
    FinancialDraft draft, {
    required int version,
  }) async {
    final body = draft.toJson();
    final saved = await _keepingServerCopy(
      mine: body,
      save: () async {
        final response = await _dio.put<Map<String, dynamic>>(
          'financial-records/$id',
          data: body,
          options: ApiHeaders.ifMatch(version),
        );
        return financialRecordFromJson(response.data!);
      },
    );
    await _store(saved);
    return saved;
  }

  @override
  Future<void> delete(int id, {required int version}) async {
    await _keepingServerCopy(
      mine: const {},
      save: () => _dio.delete<Object?>(
        'financial-records/$id',
        options: ApiHeaders.ifMatch(version),
      ),
    );
    await (_db.delete(
      _db.financialRecords,
    )..where((t) => t.id.equals(id))).go();
  }

  Future<void> _store(FinancialRecord record) => _db
      .into(_db.financialRecords)
      .insert(record.toCompanion(), mode: InsertMode.insertOrReplace);

  /// Runs [save]; on a 412 the server's copy goes to the cache and the failure carries the differences.
  Future<T> _keepingServerCopy<T>({
    required Map<String, dynamic> mine,
    required Future<T> Function() save,
  }) => explainingConflict(
    () => guardApi(() async {
      try {
        return await save();
      } on DioException catch (e) {
        throw _withNumericAmount(e);
      }
    }),
    mine: mine,
    keepServerCopy: (server) => _store(financialRecordFromJson(server)),
  );
}

/// The server may write `100` or `100.0`; the edit holds a double. Reading the server's amount as a
/// double keeps the two from showing up as a difference when the amount did not change.
DioException _withNumericAmount(DioException e) {
  final response = e.response;
  final data = response?.data;
  if (response == null || response.statusCode != 412 || data is! Map) return e;
  final current = data['current'];
  if (current is! Map || current['amount'] is! num) return e;
  response.data = {
    ...data,
    'current': {...current, 'amount': (current['amount'] as num).toDouble()},
  };
  return e;
}
