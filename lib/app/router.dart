// Navigation is derived from session state so authentication transitions share one redirect policy.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../activities/activities_routes.dart';
import '../activities/presentation/activities_screen.dart';
import '../analytics/analytics_routes.dart';
import '../consent/consent_routes.dart';
import '../core/session/session_controller.dart';
import '../devices/devices_routes.dart';
import '../financial/financial_routes.dart';
import '../iam/presentation/sign_in_screen.dart';
import '../iam/presentation/sign_up_screen.dart';
import '../iam/presentation/terms_screen.dart';
import '../livestock/livestock_routes.dart';
import '../sanitary/presentation/health_screen.dart';
import '../sanitary/sanitary_routes.dart';
import '../scanner/scanner_routes.dart';
import '../subscriptions/subscriptions_routes.dart';
import '../veterinary/veterinary_routes.dart';
import 'more/more_screen.dart';
import 'role_screens.dart';
import 'router_paths.dart';
import 'shell/main_shell.dart';

export 'router_paths.dart';

/// Sends the user to the right screen for the session: nothing is shown until the stored session is
/// read, signed-out users only reach sign-in, sign-up and the terms, signed-in users never see sign-in.
String? redirectFor(SessionState session, String location) => switch (session) {
  SessionLoading() => location == Routes.splash ? null : Routes.splash,
  SignedOut() =>
    location == Routes.signIn ||
            location == Routes.signUp ||
            location == Routes.terms
        ? null
        : Routes.signIn,
  SignedIn() =>
    location == Routes.signIn ||
            location == Routes.signUp ||
            location == Routes.splash
        ? Routes.home
        : null,
};

/// App router; it re-evaluates [redirectFor] every time the session changes.
///
/// The five tabs live in a shell. Every module adds its own screens through its `*Routes` list, so this
/// file does not change when a module grows.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionControllerProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);
  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) =>
        redirectFor(ref.read(sessionControllerProvider), state.matchedLocation),
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(
        path: Routes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: Routes.signUp,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: Routes.terms,
        builder: (context, state) => const TermsScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) => const RoleHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.animals,
                builder: (context, state) => const RoleBrowseScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.health,
                builder: (context, state) => const HealthScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.activities,
                builder: (context, state) => const ActivitiesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.more,
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),
      ...livestockRoutes,
      ...sanitaryRoutes,
      ...activitiesRoutes,
      ...consentRoutes,
      ...veterinaryRoutes,
      ...financialRoutes,
      ...analyticsRoutes,
      ...devicesRoutes,
      ...subscriptionsRoutes,
      ...scannerRoutes,
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
