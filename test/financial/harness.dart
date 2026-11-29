// Test harness of the financial, analytics and devices modules: their real routes over the real
// repositories, a fake network and an in-memory database.

import 'package:anitec_flutter/core/database/app_database.dart';
import 'package:anitec_flutter/core/designsystem/theme.dart';
import 'package:anitec_flutter/core/network/network_providers.dart';
import 'package:anitec_flutter/core/session/session_controller.dart';
import 'package:anitec_flutter/core/session/user_session.dart';
import 'package:anitec_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/db.dart';
import '../support/fakes.dart';
import '../support/pump_app.dart';

/// Text of the page under the screens, to tell that a screen went back.
const startPageText = 'start page';

/// Lets the database, the fake network and the animations finish. The database answers in real time,
/// outside the fake clock, and `pumpAndSettle` alone stops as soon as no frame is pending.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}

class RoutesHarness {
  RoutesHarness(this.container, this.db, this.adapter, this.router);

  final ProviderContainer container;
  final AppDatabase db;
  final FakeAdapter adapter;
  final GoRouter router;
}

/// Opens [location] of [routes] over a start page, signed in as [session], with real repositories that
/// talk to [adapter] and store in a private in-memory database.
Future<RoutesHarness> pumpRoutes(
  WidgetTester tester, {
  required List<RouteBase> routes,
  required String location,
  required FakeAdapter adapter,
  UserSession session = rancherSession,
  Locale locale = const Locale('en'),
  List<Override> overrides = const [],
  Future<void> Function(AppDatabase db)? seed,
  double height = 2400,
}) async {
  useTallScreen(tester, height: height);
  final repos = stubRepositories();
  final base = await baseOverrides(repos: repos);
  final container = ProviderContainer(
    overrides: [
      ...base,
      dioProvider.overrideWithValue(fakeDio(adapter)),
      sessionControllerProvider.overrideWith(
        () => SignedInSessionController(session),
      ),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  // The base overrides give each test a private in-memory database.
  final db = container.read(appDatabaseProvider);
  // The database works in real time, outside the fake clock of the test.
  if (seed != null) await tester.runAsync(() => seed(db));
  final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(
        path: '/start',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text(startPageText))),
      ),
      ...routes,
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: buildAniTecTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: router,
      ),
    ),
  );
  await settle(tester);
  router.push(location);
  await settle(tester);
  return RoutesHarness(container, db, adapter, router);
}
