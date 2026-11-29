// Feature context: Livestock (farms, corrals and animals), routes and entries of the "More" tab.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/more/more_entry.dart';
import '../core/session/user_session.dart';
import '../l10n/app_localizations.dart';
import 'presentation/animal_detail_screen.dart';
import 'presentation/animal_form_screen.dart';
import 'presentation/corral_screens.dart';
import 'presentation/herd_screens.dart';

/// Paths of the livestock screens. Other modules and the scanner open an animal with
/// [animalDetailLocation].
abstract final class LivestockPaths {
  static const animalDetail = '/animal-detail/:id';
  static const animalNew = '/animal-new';
  static const animalEdit = '/animal-edit/:id';
  static const herds = '/herds';
  static const herdNew = '/herd-new';
  static const herdEdit = '/herd-edit/:id';
  static const corrals = '/corrals';
  static const corralNew = '/corral-new';
  static const corralEdit = '/corral-edit/:id';
}

/// Location of the record of animal [id] (a negative id is an animal waiting to sync).
String animalDetailLocation(int id) => '/animal-detail/$id';

/// Location of the form that registers an animal, or a batch.
const animalNewLocation = LivestockPaths.animalNew;

/// Location of the form that edits animal [id].
String animalEditLocation(int id) => '/animal-edit/$id';

/// Location of the form that adds a farm.
const herdNewLocation = LivestockPaths.herdNew;

/// Location of the form that edits farm [id].
String herdEditLocation(int id) => '/herd-edit/$id';

/// Location of the form that adds a corral.
const corralNewLocation = LivestockPaths.corralNew;

/// Location of the form that edits corral [id].
String corralEditLocation(int id) => '/corral-edit/$id';

/// Screens of this module outside the tabs. They open over the shell, with a back button.
final List<RouteBase> livestockRoutes = <RouteBase>[
  GoRoute(
    path: LivestockPaths.animalDetail,
    builder: (context, state) => AnimalDetailScreen(
      animalId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
    ),
  ),
  GoRoute(
    path: LivestockPaths.animalNew,
    builder: (context, state) => const AnimalFormScreen(),
  ),
  GoRoute(
    path: LivestockPaths.animalEdit,
    builder: (context, state) => AnimalFormScreen(
      animalId: int.tryParse(state.pathParameters['id'] ?? ''),
    ),
  ),
  GoRoute(
    path: LivestockPaths.herds,
    builder: (context, state) => const HerdListScreen(),
  ),
  GoRoute(
    path: LivestockPaths.herdNew,
    builder: (context, state) => const HerdFormScreen(),
  ),
  GoRoute(
    path: LivestockPaths.herdEdit,
    builder: (context, state) =>
        HerdFormScreen(herdId: int.tryParse(state.pathParameters['id'] ?? '')),
  ),
  GoRoute(
    path: LivestockPaths.corrals,
    builder: (context, state) => const CorralListScreen(),
  ),
  GoRoute(
    path: LivestockPaths.corralNew,
    builder: (context, state) => const CorralFormScreen(),
  ),
  GoRoute(
    path: LivestockPaths.corralEdit,
    builder: (context, state) => CorralFormScreen(
      corralId: int.tryParse(state.pathParameters['id'] ?? ''),
    ),
  ),
];

/// Rows this module adds to the "More" tab.
final List<MoreEntry> livestockMoreEntries = <MoreEntry>[
  MoreEntry.link(
    id: 'livestock-herds',
    order: 10,
    icon: Icons.landscape_outlined,
    title: (context) => AppLocalizations.of(context).livestockHerdsTitle,
    location: LivestockPaths.herds,
    roles: const {UserRole.rancher},
  ),
  MoreEntry.link(
    id: 'livestock-corrals',
    order: 11,
    icon: Icons.grid_view_outlined,
    title: (context) => AppLocalizations.of(context).livestockCorralsTitle,
    location: LivestockPaths.corrals,
    roles: const {UserRole.rancher},
  ),
];
