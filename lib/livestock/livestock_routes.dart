// Feature context: Livestock (farms, corrals and animals), routes and entries of the "More" tab.

import 'package:go_router/go_router.dart';

import '../app/more/more_entry.dart';

/// Screens of this module outside the tabs. They open over the shell, with a back button.
final List<RouteBase> livestockRoutes = <RouteBase>[];

/// Rows this module adds to the "More" tab.
final List<MoreEntry> livestockMoreEntries = <MoreEntry>[];
