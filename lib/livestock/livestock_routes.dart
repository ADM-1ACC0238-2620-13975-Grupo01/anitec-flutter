// Feature context: Livestock (farms, corrals and animals), routes and entries of the "More" tab.

import 'package:go_router/go_router.dart';

import '../app/more/more_entry.dart';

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
final List<RouteBase> livestockRoutes = <RouteBase>[];

/// Rows this module adds to the "More" tab.
final List<MoreEntry> livestockMoreEntries = <MoreEntry>[];
