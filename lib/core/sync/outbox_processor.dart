// Sequential outbox dispatcher: preserves creation dependencies and classifies failures for retry or review.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../activities/data/activities_mappers.dart';
import '../../financial/data/financial_mappers.dart';
import '../../livestock/data/livestock_mappers.dart';
import '../../sanitary/data/sanitary_mappers.dart';
import '../database/app_database.dart';
import '../network/api_headers.dart';
import '../network/app_error.dart';
import '../network/json_reader.dart';
import '../outbox/outbox.dart';

/// How a run of the processor ended.
enum SyncOutcome {
  /// Nothing left to send (changes the server refused stay marked as failed).
  done,

  /// The connection or the server failed; try again later.
  retry,

  /// The session ended; the cache, and the queue with it, is being cleared.
  stopped,
}

enum _Step { next, retry, stop }

/// Sends the changes made offline, oldest first, so a record created for an animal that was itself
/// created offline goes after it. Each change either reaches the server (and its local copy is
/// swapped for the real record), is refused (marked failed, for the user to retry or discard), or stops
/// the run to be retried.
class OutboxProcessor {
  const OutboxProcessor(this._dio, this._db);

  /// Server errors are retried this many times before the change is given up.
  static const maxServerAttempts = 5;

  final Dio _dio;
  final AppDatabase _db;

  Future<SyncOutcome> run() async {
    while (true) {
      // Read again each time: sending an animal rewrites the payloads of the records that depend on it.
      final pending = await _pending();
      if (pending.isEmpty) return SyncOutcome.done;
      switch (await _send(pending.first)) {
        case _Step.next:
          break;
        case _Step.retry:
          return SyncOutcome.retry;
        case _Step.stop:
          return SyncOutcome.stopped;
      }
    }
  }

  /// Puts every refused change back in line.
  Future<void> retryFailed() =>
      (_db.update(
        _db.pendingOperations,
      )..where((t) => t.failed.equals(true))).write(
        const PendingOperationsCompanion(
          failed: Value(false),
          attempts: Value(0),
          lastError: Value(null),
        ),
      );

  /// Gives up on the refused changes and removes the local records they had created.
  Future<void> discardFailed() async {
    final failed = await (_db.select(
      _db.pendingOperations,
    )..where((t) => t.failed.equals(true))).get();
    for (final operation in failed) {
      await _removeLocalRecord(operation);
      await _delete(operation.seq);
    }
  }

  Future<List<PendingOperationRow>> _pending() =>
      (_db.select(_db.pendingOperations)
            ..where((t) => t.failed.equals(false))
            ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
          .get();

  Future<_Step> _send(PendingOperationRow operation) =>
      switch (operation.kind) {
        OutboxKinds.createAnimal => _sendAnimal(operation),
        OutboxKinds.createHealthEvent => _sendHealthEvent(operation),
        OutboxKinds.createActivity => _sendActivity(operation),
        OutboxKinds.createFinancialRecord => _sendFinancialRecord(operation),
        _ => _fail(operation, OutboxFailures.rejected),
      };

  /// The key to send: the stored one, or a stable one for changes queued before keys existed.
  String _keyOf(PendingOperationRow operation) =>
      operation.idempotencyKey.isEmpty
      ? 'legacy-${operation.seq}-${operation.createdAt}'
      : operation.idempotencyKey;

  Map<String, dynamic> _bodyOf(PendingOperationRow operation) =>
      jsonDecode(operation.payload) as Map<String, dynamic>;

  Future<Map<String, dynamic>> _post(
    String path,
    PendingOperationRow operation,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      path,
      data: _bodyOf(operation),
      options: ApiHeaders.idempotent(_keyOf(operation)),
    );
    return response.data!;
  }

  Future<_Step> _sendAnimal(PendingOperationRow operation) async {
    final body = _bodyOf(operation);
    try {
      final created = await guardApi(() async {
        // After an ambiguous failure the first try may have succeeded without us hearing back: look for it.
        if (operation.attempts > 0) {
          final existing = jsonList((await _dio.get<Object?>('animals')).data)
              .map(animalFromJson)
              .where((a) => a.tag == body['tag'] && a.herdId == body['herdId'])
              .firstOrNull;
          if (existing != null) return existing;
        }
        return animalFromJson(await _post('animals', operation));
      });
      await _db.transaction(() async {
        await (_db.delete(
          _db.animals,
        )..where((t) => t.id.equals(operation.localId))).go();
        await _db
            .into(_db.animals)
            .insert(created.toCompanion(), mode: InsertMode.insertOrReplace);
        // Records created for the offline animal must point to the real one.
        await (_db.update(_db.healthEvents)
              ..where((t) => t.animalId.equals(operation.localId)))
            .write(HealthEventsCompanion(animalId: Value(created.id)));
        await _repointDependents(operation.localId, created.id);
        await _delete(operation.seq);
      });
      return _Step.next;
    } on AppException catch (e) {
      return _failure(operation, e.error);
    }
  }

  Future<_Step> _sendHealthEvent(PendingOperationRow operation) async {
    // Its animal was created offline too and has not reached the server (or was refused).
    if (((_bodyOf(operation))['animalId'] as num).toInt() < 0) {
      return _fail(operation, OutboxFailures.dependency);
    }
    try {
      final created = healthEventFromJson(
        await guardApi(() => _post('health-events', operation)),
      );
      await _db.transaction(() async {
        await (_db.delete(
          _db.healthEvents,
        )..where((t) => t.id.equals(operation.localId))).go();
        await _db
            .into(_db.healthEvents)
            .insert(created.toCompanion(), mode: InsertMode.insertOrReplace);
        await _delete(operation.seq);
      });
      return _Step.next;
    } on AppException catch (e) {
      return _failure(operation, e.error);
    }
  }

  Future<_Step> _sendActivity(PendingOperationRow operation) async {
    try {
      final created = activityFromJson(
        await guardApi(() => _post('farm-events', operation)),
      );
      await _db.transaction(() async {
        await (_db.delete(
          _db.activities,
        )..where((t) => t.id.equals(operation.localId))).go();
        await _db
            .into(_db.activities)
            .insert(created.toCompanion(), mode: InsertMode.insertOrReplace);
        await _delete(operation.seq);
      });
      return _Step.next;
    } on AppException catch (e) {
      return _failure(operation, e.error);
    }
  }

  Future<_Step> _sendFinancialRecord(PendingOperationRow operation) async {
    try {
      final created = financialRecordFromJson(
        await guardApi(() => _post('financial-records', operation)),
      );
      await _db.transaction(() async {
        await (_db.delete(
          _db.financialRecords,
        )..where((t) => t.id.equals(operation.localId))).go();
        await _db
            .into(_db.financialRecords)
            .insert(created.toCompanion(), mode: InsertMode.insertOrReplace);
        await _delete(operation.seq);
      });
      return _Step.next;
    } on AppException catch (e) {
      return _failure(operation, e.error);
    }
  }

  /// Health records queued for an animal that just got its real id must point to it.
  Future<void> _repointDependents(int localAnimalId, int realAnimalId) async {
    final dependents = await (_db.select(
      _db.pendingOperations,
    )..where((t) => t.kind.equals(OutboxKinds.createHealthEvent))).get();
    for (final dependent in dependents) {
      final body = _bodyOf(dependent);
      if ((body['animalId'] as num?)?.toInt() == localAnimalId) {
        body['animalId'] = realAnimalId;
        await (_db.update(
          _db.pendingOperations,
        )..where((t) => t.seq.equals(dependent.seq))).write(
          PendingOperationsCompanion(payload: Value(jsonEncode(body))),
        );
      }
    }
  }

  Future<_Step> _failure(PendingOperationRow operation, AppError error) async =>
      switch (error) {
        UnauthorizedError() => _Step.stop,
        // The device or the server is not answering: keep the change and try again later.
        NetworkError() => await _retryLater(operation),
        ServerError() || UnknownError() =>
          operation.attempts + 1 >= maxServerAttempts
              ? await _fail(operation, OutboxFailures.server)
              : await _retryLater(operation),
        ConflictError() ||
        OutOfDateError() ||
        EmailTakenError() ||
        UsernameTakenError() => await _fail(operation, OutboxFailures.conflict),
        ForbiddenError() => await _fail(operation, OutboxFailures.forbidden),
        NotFoundError() => await _fail(operation, OutboxFailures.notFound),
        ValidationError() => await _fail(operation, OutboxFailures.rejected),
      };

  Future<_Step> _retryLater(PendingOperationRow operation) async {
    await (_db.update(
      _db.pendingOperations,
    )..where((t) => t.seq.equals(operation.seq))).write(
      PendingOperationsCompanion(attempts: Value(operation.attempts + 1)),
    );
    return _Step.retry;
  }

  Future<_Step> _fail(PendingOperationRow operation, String reason) async {
    await (_db.update(
      _db.pendingOperations,
    )..where((t) => t.seq.equals(operation.seq))).write(
      PendingOperationsCompanion(
        failed: const Value(true),
        lastError: Value(reason),
      ),
    );
    return _Step.next;
  }

  Future<void> _delete(int seq) =>
      (_db.delete(_db.pendingOperations)..where((t) => t.seq.equals(seq))).go();

  Future<void> _removeLocalRecord(PendingOperationRow operation) async {
    switch (operation.kind) {
      case OutboxKinds.createAnimal:
        await (_db.delete(
          _db.animals,
        )..where((t) => t.id.equals(operation.localId))).go();
      case OutboxKinds.createHealthEvent:
        await (_db.delete(
          _db.healthEvents,
        )..where((t) => t.id.equals(operation.localId))).go();
      case OutboxKinds.createActivity:
        await (_db.delete(
          _db.activities,
        )..where((t) => t.id.equals(operation.localId))).go();
      case OutboxKinds.createFinancialRecord:
        await (_db.delete(
          _db.financialRecords,
        )..where((t) => t.id.equals(operation.localId))).go();
    }
  }
}
