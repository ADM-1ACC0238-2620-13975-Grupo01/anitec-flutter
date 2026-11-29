// Feature context: Veterinarian consent on the rancher side, routes and entries of the "More" tab.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/more/more_entry.dart';
import '../core/session/user_session.dart';
import '../l10n/app_localizations.dart';
import 'consent_providers.dart';
import 'presentation/consent_screen.dart';

/// Where the rancher answers the requests of the veterinarians.
const consentPath = '/veterinarians';

/// Screens of this module outside the tabs. They open over the shell, with a back button.
final List<RouteBase> consentRoutes = <RouteBase>[
  GoRoute(
    path: consentPath,
    builder: (context, state) => const ConsentScreen(),
  ),
];

/// Rows this module adds to the "More" tab.
final List<MoreEntry> consentMoreEntries = <MoreEntry>[
  MoreEntry.link(
    id: 'consent',
    order: 10,
    icon: Icons.medical_services_outlined,
    title: (context) => AppLocalizations.of(context).consentMoreTitle,
    location: consentPath,
    roles: const {UserRole.rancher},
    // The number of requests waiting for an answer; the last known one stays while it reloads.
    badge: (ref) => ref.watch(pendingRequestsCountProvider).value ?? 0,
  ),
];
