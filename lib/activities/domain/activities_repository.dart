// Feature context: activity data access contract.

import 'activity.dart';

/// Farm activities the signed-in user may see, read from the local cache.
abstract interface class ActivitiesRepository {
  /// Cached activities, updated after every refresh or change.
  Stream<List<Activity>> watchActivities();

  /// Replaces the cached activities with the ones the user may see. A veterinarian's clients must be
  /// refreshed first. Failures surface as `AppException`.
  Future<void> refresh();
}
