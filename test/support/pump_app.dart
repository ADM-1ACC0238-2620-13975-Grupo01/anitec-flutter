import 'package:anitec_flutter/activities/activities_providers.dart';
import 'package:anitec_flutter/app/anitec_app.dart';
import 'package:anitec_flutter/app/home/home_controller.dart';
import 'package:anitec_flutter/core/database/app_database.dart';
import 'package:anitec_flutter/core/designsystem/theme.dart';
import 'package:anitec_flutter/core/sync/outbox_processor.dart';
import 'package:anitec_flutter/core/sync/sync_providers.dart';
import 'package:anitec_flutter/core/i18n/locale_controller.dart';
import 'package:anitec_flutter/core/session/session_controller.dart';
import 'package:anitec_flutter/iam/iam_providers.dart';
import 'package:anitec_flutter/l10n/app_localizations.dart';
import 'package:anitec_flutter/livestock/livestock_providers.dart';
import 'package:anitec_flutter/subscriptions/domain/checkout_ports.dart';
import 'package:anitec_flutter/subscriptions/subscriptions_providers.dart';
import 'package:anitec_flutter/sanitary/sanitary_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

/// Tall enough for the whole dashboard to be built by the lazy list. Pull-to-refresh needs a drag
/// of a quarter of the height, so tests that pull use a shorter screen.
void useTallScreen(WidgetTester tester, {double height = 2400}) {
  tester.view.physicalSize = Size(420, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<List<Override>> baseOverrides({
  Map<String, Object> preferences = const {},
  required StubRepos repos,
}) async {
  SharedPreferences.setMockInitialValues(preferences);
  return [
    sharedPreferencesProvider.overrideWithValue(
      await SharedPreferences.getInstance(),
    ),
    livestockRepositoryProvider.overrideWithValue(repos.livestock),
    sanitaryRepositoryProvider.overrideWithValue(repos.sanitary),
    activitiesRepositoryProvider.overrideWithValue(repos.activities),
    dataRefresherProvider.overrideWithValue(repos.refresher()),
    // Nothing leaves the test: the processor only reports that there is nothing to send.
    outboxProcessorProvider.overrideWithValue(_idleProcessor()),
    // The real connectivity plugin does not exist in tests.
    connectivityProvider.overrideWith((ref) => const Stream<bool>.empty()),
    // Signing out clears the local database; each test gets a private in-memory one.
    appDatabaseProvider.overrideWith((ref) {
      final database = AppDatabase(NativeDatabase.memory());
      ref.onDispose(database.close);
      return database;
    }),
    clockProvider.overrideWithValue(() => today),
    // The deep link plugin does not exist in tests; no link ever opens the app.
    deepLinkSourceProvider.overrideWithValue(const _NoLinks()),
  ];
}

/// A single screen, localized and themed, signed in as the rancher.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  required StubRepos repos,
  Locale locale = const Locale('en'),
  double height = 2400,
}) async {
  useTallScreen(tester, height: height);
  final overrides = await baseOverrides(repos: repos);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...overrides,
        sessionControllerProvider.overrideWith(
          () => SignedInSessionController(rancherSession),
        ),
      ],
      child: MaterialApp(
        theme: buildAniTecTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: screen,
      ),
    ),
  );
}

/// The whole app with the real router and session, but fake network.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  required StubRepos repos,
  required MockAuthRepository auth,
  InMemorySessionStore? store,
  Map<String, Object> preferences = const {},
}) async {
  useTallScreen(tester);
  final overrides = await baseOverrides(preferences: preferences, repos: repos);
  final container = ProviderContainer(
    overrides: [
      ...overrides,
      authRepositoryProvider.overrideWithValue(auth),
      sessionStoreProvider.overrideWithValue(store ?? InMemorySessionStore()),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const AniTecApp()),
  );
  await tester.pumpAndSettle();
  return container;
}

/// Opens a tab of the bottom bar by its label.
Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

MockOutboxProcessor _idleProcessor() {
  final processor = MockOutboxProcessor();
  when(processor.run).thenAnswer((_) async => SyncOutcome.done);
  when(processor.retryFailed).thenAnswer((_) async {});
  when(processor.discardFailed).thenAnswer((_) async {});
  return processor;
}

/// Links that open the app: none.
class _NoLinks implements DeepLinkSource {
  const _NoLinks();

  @override
  Stream<String> get links => const Stream<String>.empty();
}
