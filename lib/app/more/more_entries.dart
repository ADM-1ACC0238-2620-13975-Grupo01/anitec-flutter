// Feature context: every row the modules add to the "More" tab.

import '../../activities/activities_routes.dart';
import '../../analytics/analytics_routes.dart';
import '../../consent/consent_routes.dart';
import '../../devices/devices_routes.dart';
import '../../financial/financial_routes.dart';
import '../../livestock/livestock_routes.dart';
import '../../sanitary/sanitary_routes.dart';
import '../../subscriptions/subscriptions_routes.dart';
import '../../veterinary/veterinary_routes.dart';
import 'more_entry.dart';

/// The rows of all modules; the "More" screen filters them by role and sorts them by `order`.
final List<MoreEntry> allMoreEntries = <MoreEntry>[
  ...livestockMoreEntries,
  ...sanitaryMoreEntries,
  ...activitiesMoreEntries,
  ...consentMoreEntries,
  ...veterinaryMoreEntries,
  ...financialMoreEntries,
  ...analyticsMoreEntries,
  ...devicesMoreEntries,
  ...subscriptionsMoreEntries,
];
