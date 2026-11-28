// Feature context: sanitary data access contract.

import 'health_event.dart';

/// Health records the signed-in user may see, read from the local cache.
abstract interface class SanitaryRepository {
  /// Cached health records, updated after every refresh or change.
  Stream<List<HealthEvent>> watchEvents();

  /// Replaces the cached records with the ones of the animals the user can see. Run it after the
  /// livestock refresh. Failures surface as `AppException`.
  Future<void> refresh();
}
