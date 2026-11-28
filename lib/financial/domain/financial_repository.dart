// Feature context: financial data access contract.

import 'financial_record.dart';

/// Income and expenses of the signed-in rancher, read from the local cache.
abstract interface class FinancialRepository {
  /// Cached records, updated after every refresh or change.
  Stream<List<FinancialRecord>> watchRecords();

  /// Replaces the cached records with the rancher's own. Veterinarians have none. Failures surface as
  /// `AppException`.
  Future<void> refresh();
}
