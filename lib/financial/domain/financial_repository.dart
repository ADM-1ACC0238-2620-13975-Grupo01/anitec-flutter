// Feature context: financial data access contract.

import '../../core/outbox/offline_create.dart';
import 'financial_record.dart';

/// Income and expenses of the signed-in rancher, read from the local cache.
abstract interface class FinancialRepository {
  /// Cached records, updated after every refresh or change.
  Stream<List<FinancialRecord>> watchRecords();

  /// Replaces the cached records with the rancher's own. Veterinarians have none. Failures surface as
  /// `AppException`.
  Future<void> refresh();

  /// Creates a record. Without a connection it is queued and cached under a negative id
  /// ([Queued]); any other failure surfaces as `AppException`.
  Future<CreateResult<FinancialRecord>> create(FinancialDraft draft);

  /// Saves an edit based on [version] (sent as `If-Match`) and caches the answer. Online only. A record
  /// that changed on the server fails with an `OutOfDateError` carrying the field differences, and the
  /// server copy is cached.
  Future<FinancialRecord> update(
    int id,
    FinancialDraft draft, {
    required int version,
  });

  /// Deletes a record based on [version] (sent as `If-Match`). Online only.
  Future<void> delete(int id, {required int version});
}
