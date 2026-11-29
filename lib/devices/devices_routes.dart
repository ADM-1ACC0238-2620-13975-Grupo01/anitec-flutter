// Feature context: IoT devices, routes and entries of the "More" tab.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/more/more_entry.dart';
import '../l10n/app_localizations.dart';
import 'presentation/device_form_screen.dart';
import 'presentation/device_history_screen.dart';
import 'presentation/devices_screen.dart';

/// Paths of the device screens.
abstract final class DevicesPaths {
  static const list = '/devices';
  static const create = '/devices/new';

  /// Edit form of the device with [id].
  static String edit(int id) => '/devices/$id/edit';

  /// Reading history of the device with [id].
  static String history(int id) => '/devices/$id/history';
}

/// Screens of this module outside the tabs. They open over the shell, with a back button.
final List<RouteBase> devicesRoutes = <RouteBase>[
  GoRoute(
    path: DevicesPaths.list,
    builder: (context, state) => const DevicesScreen(),
  ),
  GoRoute(
    path: DevicesPaths.create,
    builder: (context, state) => const DeviceFormScreen(),
  ),
  GoRoute(
    path: '/devices/:id/edit',
    builder: (context, state) => DeviceFormScreen(
      deviceId: int.tryParse(state.pathParameters['id'] ?? ''),
    ),
  ),
  GoRoute(
    path: '/devices/:id/history',
    builder: (context, state) => DeviceHistoryScreen(
      deviceId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
    ),
  ),
];

/// Rows this module adds to the "More" tab. Both roles read devices; only ranchers manage them.
final List<MoreEntry> devicesMoreEntries = <MoreEntry>[
  MoreEntry.link(
    id: 'devices',
    order: 80,
    icon: Icons.sensors,
    title: (context) => AppLocalizations.of(context).devicesNavTitle,
    location: DevicesPaths.list,
  ),
];
