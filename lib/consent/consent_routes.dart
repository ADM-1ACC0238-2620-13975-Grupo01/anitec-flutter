// Feature context: Veterinarian consent on the rancher side, routes and entries of the "More" tab.

import 'package:go_router/go_router.dart';

import '../app/more/more_entry.dart';

/// Screens of this module outside the tabs. They open over the shell, with a back button.
final List<RouteBase> consentRoutes = <RouteBase>[];

/// Rows this module adds to the "More" tab.
final List<MoreEntry> consentMoreEntries = <MoreEntry>[];
