// Feature context: Sanitary records, routes and entries of the "More" tab.

import 'package:go_router/go_router.dart';

import '../app/more/more_entry.dart';

/// Path of the health event form; the livestock and veterinary modules link to it.
const healthFormPath = '/health-form';

/// Location of the health event form: a new record (for [animalId] when given), or the edit of
/// [eventId].
String healthFormLocation({int? animalId, int? eventId}) => Uri(
  path: healthFormPath,
  queryParameters: {
    if (animalId != null) 'animalId': '$animalId',
    if (eventId != null) 'eventId': '$eventId',
  },
).toString();

/// Screens of this module outside the tabs. They open over the shell, with a back button.
final List<RouteBase> sanitaryRoutes = <RouteBase>[];

/// Rows this module adds to the "More" tab.
final List<MoreEntry> sanitaryMoreEntries = <MoreEntry>[];
