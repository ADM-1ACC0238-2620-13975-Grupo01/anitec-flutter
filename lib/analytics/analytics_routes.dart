// Feature context: Analytics, routes and entries of the "More" tab.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/more/more_entry.dart';
import '../l10n/app_localizations.dart';
import 'presentation/analytics_screen.dart';

/// Paths of the analytics screens.
abstract final class AnalyticsPaths {
  static const screen = '/analytics';
}

/// Screens of this module outside the tabs. They open over the shell, with a back button.
final List<RouteBase> analyticsRoutes = <RouteBase>[
  GoRoute(
    path: AnalyticsPaths.screen,
    builder: (context, state) => const AnalyticsScreen(),
  ),
];

/// Rows this module adds to the "More" tab. Both roles have indicators, each its own.
final List<MoreEntry> analyticsMoreEntries = <MoreEntry>[
  MoreEntry.link(
    id: 'analytics',
    order: 70,
    icon: Icons.insights_outlined,
    title: (context) => AppLocalizations.of(context).analyticsNavTitle,
    location: AnalyticsPaths.screen,
  ),
];
