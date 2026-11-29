// Feature context: sanitary data access contract.

import '../../core/outbox/offline_create.dart';
import 'health_event.dart';

/// Health records the signed-in user may see, read from the local cache.
abstract interface class SanitaryRepository {
  /// Cached health records, updated after every refresh or change.
  Stream<List<HealthEvent>> watchEvents();

  /// Replaces the cached records with the ones of the animals the user can see. Run it after the
  /// livestock refresh. Failures surface as `AppException`.
  Future<void> refresh();

  /// Creates a record. Without a connection it waits in the outbox and is cached under a negative id.
  Future<CreateResult<HealthEvent>> create(HealthEventDraft draft);

  /// Edits a record against `draft.baseVersion` (online only). A record that changed meanwhile fails
  /// with an `OutOfDateError` and the server copy is cached.
  Future<HealthEvent> update(int id, HealthEventDraft draft);

  /// Deletes a record on the server and in the cache (online only), against [version] when known.
  Future<void> delete(int id, {int? version});
}
