// Feature context: Veterinarian clients and patients, routes and entries of the "More" tab.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/more/more_entry.dart';
import '../core/session/user_session.dart';
import '../l10n/app_localizations.dart';
import 'presentation/add_client_screen.dart';
import 'presentation/clients_screen.dart';
import 'presentation/patient_history_screen.dart';
import 'veterinary_paths.dart';

export 'veterinary_paths.dart' show patientHistoryLocation;

/// Screens of this module outside the tabs. They open over the shell, with a back button.
final List<RouteBase> veterinaryRoutes = <RouteBase>[
  GoRoute(
    path: clientsPath,
    builder: (context, state) => const ClientsScreen(),
  ),
  GoRoute(
    path: addClientPath,
    builder: (context, state) => const AddClientScreen(),
  ),
  GoRoute(
    path: patientHistoryPath,
    builder: (context, state) => PatientHistoryScreen(
      animalId: int.tryParse(state.pathParameters['animalId'] ?? ''),
    ),
  ),
];

/// Rows this module adds to the "More" tab.
final List<MoreEntry> veterinaryMoreEntries = <MoreEntry>[
  MoreEntry.link(
    id: 'veterinary-clients',
    order: 10,
    icon: Icons.people_outline,
    title: (context) => AppLocalizations.of(context).veterinaryClientsTitle,
    location: clientsPath,
    roles: const {UserRole.veterinarian},
  ),
];
