// Feature context: the joined cache the veterinarian screens read.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../activities/activities_providers.dart';
import '../app/home/home_controller.dart';
import '../livestock/livestock_providers.dart';
import '../sanitary/sanitary_providers.dart';
import 'data/vet_data_stream.dart';
import 'domain/vet_scope.dart';
import 'veterinary_providers.dart';

/// What the veterinarian screens read: the cached clients, farms, animals, health records and
/// activities, joined. It updates whenever any of them changes, so every screen shows data at once and
/// offline. The caches already hold only what the veterinarian may see; `VetScope` narrows it to the
/// clients who accepted.
///
/// It lives apart from `veterinary_providers.dart` because the sync providers import that file, and
/// this one needs the clock of the home module, which imports the sync providers.
final vetDataProvider = StreamProvider.autoDispose<VetData>(
  (ref) => watchVetData(
    clients: ref.watch(veterinaryRepositoryProvider).watchClients(),
    herds: ref.watch(livestockRepositoryProvider).watchHerds(),
    animals: ref.watch(livestockRepositoryProvider).watchAnimals(),
    events: ref.watch(sanitaryRepositoryProvider).watchEvents(),
    activities: ref.watch(activitiesRepositoryProvider).watchActivities(),
    today: ref.watch(clockProvider),
  ),
);
