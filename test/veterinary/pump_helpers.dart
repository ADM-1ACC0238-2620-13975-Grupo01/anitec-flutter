import 'package:anitec_flutter/activities/domain/activity.dart';
import 'package:anitec_flutter/core/designsystem/theme.dart';
import 'package:anitec_flutter/core/session/session_controller.dart';
import 'package:anitec_flutter/core/session/user_session.dart';
import 'package:anitec_flutter/l10n/app_localizations.dart';
import 'package:anitec_flutter/livestock/domain/livestock.dart';
import 'package:anitec_flutter/sanitary/domain/health_event.dart';
import 'package:anitec_flutter/veterinary/domain/available_rancher.dart';
import 'package:anitec_flutter/veterinary/domain/vet_client.dart';
import 'package:anitec_flutter/veterinary/veterinary_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';

const spanish = Locale.fromSubtags(languageCode: 'es', countryCode: '419');

/// Makes the mocked caches of [repos] hold what a veterinarian with these clients would have cached.
void stubVetCache(
  StubRepos repos, {
  List<VetClient> clients = const [],
  List<Herd> herds = const [],
  List<Animal> animals = const [],
  List<HealthEvent> events = const [],
  List<Activity> activities = const [],
}) {
  when(repos.veterinary.watchClients).thenAnswer((_) => Stream.value(clients));
  when(repos.livestock.watchHerds).thenAnswer((_) => Stream.value(herds));
  when(repos.livestock.watchAnimals).thenAnswer((_) => Stream.value(animals));
  when(repos.sanitary.watchEvents).thenAnswer((_) => Stream.value(events));
  when(repos.activities.watchActivities)
      .thenAnswer((_) => Stream.value(activities));
}

/// Pumps [routes] as the app does, signed in as [session], over the stub repositories of [repos].
Future<void> pumpRouted(
  WidgetTester tester, {
  required StubRepos repos,
  required String initialLocation,
  required List<RouteBase> routes,
  UserSession session = veterinarianSession,
  List<Override> overrides = const [],
  Locale locale = const Locale('en'),
  double height = 2400,

  /// Waits for the animations to end; a screen that shows a spinner never does.
  bool settle = true,
}) async {
  useTallScreen(tester, height: height);
  final base = await baseOverrides(repos: repos);
  final router = GoRouter(initialLocation: initialLocation, routes: routes);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...base,
        veterinaryRepositoryProvider.overrideWithValue(repos.veterinary),
        sessionControllerProvider.overrideWith(
          () => SignedInSessionController(session),
        ),
        ...overrides,
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: buildAniTecTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

/// A rancher of the fixtures, for the add-client tests.
const carla = AvailableRancher(
  id: 11,
  username: 'carla',
  fullName: 'Carla Ruiz',
  herds: 1,
  animals: 3,
);
