// Feature context: Subscriptions and payments, routes and entries of the "More" tab.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/more/more_entry.dart';
import '../l10n/app_localizations.dart';
import 'presentation/checkout_result_screen.dart';
import 'presentation/subscriptions_screen.dart';
import 'subscriptions_paths.dart';

export 'subscriptions_paths.dart';

/// Screens of this module outside the tabs. They open over the shell, with a back button.
final List<RouteBase> subscriptionsRoutes = <RouteBase>[
  GoRoute(
    path: SubscriptionsPaths.subscriptions,
    builder: (context, state) => const SubscriptionsScreen(),
  ),
  GoRoute(
    path: SubscriptionsPaths.result,
    builder: (context, state) => CheckoutResultScreen(
      checkout: SubscriptionsPaths.returnOf(state.uri.queryParameters),
    ),
  ),
];

/// Rows this module adds to the "More" tab.
final List<MoreEntry> subscriptionsMoreEntries = <MoreEntry>[
  MoreEntry.link(
    id: 'subscriptions',
    order: 70,
    icon: Icons.credit_card,
    title: (context) => AppLocalizations.of(context).subscriptionsTitle,
    location: SubscriptionsPaths.subscriptions,
  ),
];
