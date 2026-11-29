// Feature context: activity data access contract.

import '../../core/outbox/offline_create.dart';
import 'activity.dart';

/// Farm activities the signed-in user may see, read from the local cache.
abstract interface class ActivitiesRepository {
  /// Cached activities, updated after every refresh or change.
  Stream<List<Activity>> watchActivities();

  /// Replaces the cached activities with the ones the user may see. A veterinarian's clients must be
  /// refreshed first. Failures surface as `AppException`.
  Future<void> refresh();

  /// Creates an activity. Without a connection it waits in the outbox and is cached under a negative id.
  Future<CreateResult<Activity>> create(ActivityDraft draft);

  /// Edits an activity against `draft.baseVersion` (online only). An activity that changed meanwhile
  /// fails with an `OutOfDateError` and the server copy is cached.
  Future<Activity> update(int id, ActivityDraft draft);

  /// Deletes an activity on the server and in the cache (online only), against [version] when known.
  Future<void> delete(int id, {int? version});
}
