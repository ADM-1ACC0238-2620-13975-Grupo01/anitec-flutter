// Feature context: Finance, routes and entries of the "More" tab.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/more/more_entry.dart';
import '../core/session/user_session.dart';
import '../l10n/app_localizations.dart';
import 'presentation/financial_form_screen.dart';
import 'presentation/financial_screen.dart';

/// Paths of the finance screens.
abstract final class FinancialPaths {
  static const list = '/finance';
  static const create = '/finance/new';

  /// Edit form of the record with [id].
  static String edit(int id) => '/finance/$id/edit';
}

/// Screens of this module outside the tabs. They open over the shell, with a back button.
final List<RouteBase> financialRoutes = <RouteBase>[
  GoRoute(
    path: FinancialPaths.list,
    builder: (context, state) => const FinancialScreen(),
  ),
  GoRoute(
    path: FinancialPaths.create,
    builder: (context, state) => const FinancialFormScreen(),
  ),
  GoRoute(
    path: '/finance/:id/edit',
    builder: (context, state) => FinancialFormScreen(
      recordId: int.tryParse(state.pathParameters['id'] ?? ''),
    ),
  ),
];

/// Rows this module adds to the "More" tab. Finance belongs to the rancher, as on Android.
final List<MoreEntry> financialMoreEntries = <MoreEntry>[
  MoreEntry.link(
    id: 'finance',
    order: 60,
    icon: Icons.account_balance_wallet_outlined,
    title: (context) => AppLocalizations.of(context).financialNavTitle,
    location: FinancialPaths.list,
    roles: const {UserRole.rancher},
  ),
];
