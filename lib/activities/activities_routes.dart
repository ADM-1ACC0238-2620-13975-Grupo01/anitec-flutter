// Feature context: Activities and reminders, routes and entries of the "More" tab.

import 'package:go_router/go_router.dart';

import '../app/more/more_entry.dart';
import '../reminders/reminders_routes.dart';
import 'presentation/activity_form_screen.dart';

/// Path of the activity form; reminders and other modules link to it.
const activityFormPath = '/activity-form';

/// Location of the activity form: a new activity, or the edit of [activityId].
String activityFormLocation({int? activityId}) => Uri(
  path: activityFormPath,
  queryParameters: activityId == null ? null : {'activityId': '$activityId'},
).toString();

/// Screens of this module outside the tabs. They open over the shell, with a back button.
final List<RouteBase> activitiesRoutes = <RouteBase>[
  GoRoute(
    path: activityFormPath,
    builder: (context, state) => ActivityFormScreen(
      activityId: int.tryParse(state.uri.queryParameters['activityId'] ?? ''),
    ),
  ),
];

/// Rows this module adds to the "More" tab.
final List<MoreEntry> activitiesMoreEntries = <MoreEntry>[
  ...remindersMoreEntries,
];
