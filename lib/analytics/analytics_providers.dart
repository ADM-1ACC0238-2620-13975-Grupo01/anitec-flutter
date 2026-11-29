// Feature context: analytics dependency providers.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../activities/activities_providers.dart';
import '../activities/domain/activity.dart';
import '../app/home/home_controller.dart';
import '../core/session/session_controller.dart';
import '../core/session/user_session.dart';
import '../financial/financial_providers.dart';
import '../livestock/domain/livestock.dart';
import '../livestock/livestock_providers.dart';
import '../sanitary/domain/health_event.dart';
import '../sanitary/sanitary_providers.dart';
import '../veterinary/domain/vet_client.dart';
import '../veterinary/veterinary_providers.dart';
import 'domain/analytics.dart';

final _herdsProvider = StreamProvider.autoDispose<List<Herd>>(
  (ref) => ref.watch(livestockRepositoryProvider).watchHerds(),
);

final _animalsProvider = StreamProvider.autoDispose<List<Animal>>(
  (ref) => ref.watch(livestockRepositoryProvider).watchAnimals(),
);

final _eventsProvider = StreamProvider.autoDispose<List<HealthEvent>>(
  (ref) => ref.watch(sanitaryRepositoryProvider).watchEvents(),
);

final _activitiesProvider = StreamProvider.autoDispose<List<Activity>>(
  (ref) => ref.watch(activitiesRepositoryProvider).watchActivities(),
);

final _clientsProvider = StreamProvider.autoDispose<List<VetClient>>(
  (ref) => ref.watch(veterinaryRepositoryProvider).watchClients(),
);

/// The role of the signed-in user, which decides what the screen shows. A rancher until proven
/// otherwise, as on Android.
final analyticsRoleProvider = Provider.autoDispose<UserRole>((ref) {
  final session = ref.watch(sessionControllerProvider);
  return session is SignedIn ? session.session.role : UserRole.rancher;
});

/// Indicators of the signed-in user, computed from the cache. Null until the cache of farms, animals
/// and records has been read once; the other sources count as empty until they answer.
final analyticsSnapshotProvider = Provider.autoDispose<AnalyticsSnapshot?>((
  ref,
) {
  final herds = ref.watch(_herdsProvider).value;
  final animals = ref.watch(_animalsProvider).value;
  final events = ref.watch(_eventsProvider).value;
  if (herds == null || animals == null || events == null) return null;
  final role = ref.watch(analyticsRoleProvider);
  return AnalyticsCalculator.compute(
    herds: herds,
    animals: animals,
    events: events,
    activities: ref.watch(_activitiesProvider).value ?? const [],
    // Finance belongs to the rancher.
    records: role == UserRole.rancher
        ? ref.watch(financialRecordsProvider).value ?? const []
        : const [],
    clientCount: acceptedRancherIds(
      ref.watch(_clientsProvider).value ?? const [],
    ).length,
    today: ref.watch(clockProvider)(),
  );
});
