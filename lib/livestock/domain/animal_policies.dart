// Client-side placement and batch safeguards applied before submitting livestock commands (US-009, US-010).

import 'livestock.dart';

abstract final class AnimalPlacementPolicy {
  /// Inclusive lower bound of a batch registration.
  static const minBatch = 1;

  /// Inclusive upper bound of a batch registration.
  static const maxBatch = 500;

  /// True when [corralId] names a corral that belongs to [herdId].
  static bool isValidPlacement(
    int herdId,
    int? corralId,
    List<Corral> corrals,
  ) =>
      corralId != null &&
      corrals.any((c) => c.id == corralId && c.herdId == herdId);

  /// True when [quantity] is within [minBatch]..[maxBatch].
  static bool isValidBatchSize(int quantity) =>
      quantity >= minBatch && quantity <= maxBatch;
}
