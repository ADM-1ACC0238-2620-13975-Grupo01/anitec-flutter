// Durable offline queue: sequence order preserves dependencies and stored keys make retries idempotent.

import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../network/api_headers.dart';

/// Types of offline change the outbox knows how to send.
abstract final class OutboxKinds {
  static const createAnimal = 'create_animal';
  static const createHealthEvent = 'create_health_event';
  static const createActivity = 'create_activity';
  static const createFinancialRecord = 'create_financial_record';
}

/// Why a change was given up on; shown to the user as a generic message, never the server text.
abstract final class OutboxFailures {
  static const rejected = 'rejected';
  static const conflict = 'conflict';
  static const forbidden = 'forbidden';
  static const notFound = 'not_found';
  static const server = 'server';
  static const dependency = 'dependency';
}

/// What repositories use to park a change while the device is offline.
class OutboxQueue {
  OutboxQueue(this._db, {this.onEnqueue});

  final AppDatabase _db;

  /// Starts a send of the pending changes; called after every [enqueue].
  final void Function()? onEnqueue;

  /// Every change in the order it was made, refreshed when the queue changes.
  Stream<List<PendingOperationRow>> watchAll() => (_db.select(
    _db.pendingOperations,
  )..orderBy([(t) => OrderingTerm.asc(t.seq)])).watch();

  /// Stores [body] as a change of [kind], asks for a send and returns the negative id that the local
  /// copy of the record must use. Pass the [idempotencyKey] already used by the first, online try so the
  /// server can recognise it if that try did reach it; without one a new key is made.
  Future<int> enqueue({
    required String kind,
    required Map<String, dynamic> body,
    String? idempotencyKey,
  }) async {
    final localId = await _db.transaction(() async {
      final rows = await _db.select(_db.pendingOperations).get();
      final lowest = rows.fold<int>(0, (m, row) => math.min(m, row.localId));
      final id = lowest - 1;
      await _db
          .into(_db.pendingOperations)
          .insert(
            PendingOperationsCompanion.insert(
              kind: kind,
              localId: id,
              payload: jsonEncode(body),
              createdAt: DateTime.now().millisecondsSinceEpoch,
              idempotencyKey: Value(idempotencyKey ?? newIdempotencyKey()),
            ),
          );
      return id;
    });
    onEnqueue?.call();
    return localId;
  }
}
