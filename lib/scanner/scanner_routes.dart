// Feature context: QR scanner, opened from the app bar of the shell.

import 'package:go_router/go_router.dart';

import '../app/router_paths.dart';
import 'presentation/scanner_screen.dart';

/// Scanner screen, over the shell with a back button.
final List<RouteBase> scannerRoutes = <RouteBase>[
  GoRoute(
    path: Routes.scanner,
    builder: (context, state) => const ScannerScreen(),
  ),
];
