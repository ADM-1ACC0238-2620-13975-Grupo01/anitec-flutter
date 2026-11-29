// Feature context: QR scanner, opened from the app bar of the shell.

import 'package:go_router/go_router.dart';

import '../app/router_paths.dart';
import '../core/designsystem/coming_soon.dart';

/// Scanner screen. The scanner module replaces the placeholder with the camera.
final List<RouteBase> scannerRoutes = <RouteBase>[
  GoRoute(
    path: Routes.scanner,
    builder: (context, state) => const ComingSoonScreen(title: ''),
  ),
];
