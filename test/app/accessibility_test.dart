// Accessibility checks of the main screens (US-042, TS-012): tap targets, labels, contrast and text
// at 200 % without overflowing.

import 'package:anitec_flutter/core/session/user_session.dart';
import 'package:anitec_flutter/activities/presentation/activity_form_screen.dart';
import 'package:anitec_flutter/financial/presentation/financial_form_screen.dart';
import 'package:anitec_flutter/iam/presentation/sign_in_screen.dart';
import 'package:anitec_flutter/iam/presentation/sign_up_screen.dart';
import 'package:anitec_flutter/livestock/presentation/animal_form_screen.dart';
import 'package:anitec_flutter/sanitary/presentation/health_form_screen.dart';
import 'package:anitec_flutter/scanner/presentation/scanner_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';

void main() {
  late MockAuthRepository auth;

  setUp(() => auth = MockAuthRepository());

  /// Opens [tab] of the app signed in as [session], with the text scaled by [scale].
  Future<void> open(
    WidgetTester tester,
    UserSession session,
    String tab, {
    double scale = 1.0,
  }) async {
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpApp(
      tester,
      repos: stubRepositories(),
      auth: auth,
      store: InMemorySessionStore(session),
    );
    if (tab != 'Home') await openTab(tester, tab);
  }

  final screens = <(String, UserSession, String)>[
    ('rancher Home', rancherSession, 'Home'),
    ('rancher Animals', rancherSession, 'Animals'),
    ('rancher Health', rancherSession, 'Health'),
    ('rancher Activities', rancherSession, 'Activities'),
    ('rancher More', rancherSession, 'More'),
    ('veterinarian Home', veterinarianSession, 'Home'),
    ('veterinarian Patients', veterinarianSession, 'Patients'),
    ('veterinarian More', veterinarianSession, 'More'),
  ];

  for (final (name, session, tab) in screens) {
    group(name, () {
      testWidgets('tap targets are at least 48 dp and labelled', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await open(tester, session, tab);

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      });

      testWidgets('text has enough contrast', (tester) async {
        final semantics = tester.ensureSemantics();
        await open(tester, session, tab);

        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });

      testWidgets('text at 200 % does not overflow', (tester) async {
        await open(tester, session, tab, scale: 2.0);
        await tester.pumpAndSettle();

        // An overflow is reported as an exception of the framework.
        expect(tester.takeException(), isNull);
      });
    });
  }

  // Screens opened over the tabs that can be built on their own with the data of the fixtures. The
  // ones that need the router or their own repositories (finance, analytics, devices, clients,
  // subscriptions) are checked on the emulator with the system font at 200 %.
  final secondary = <(String, Widget Function())>[
    ('sign-in', () => const SignInScreen()),
    ('sign-up', () => const SignUpScreen()),
    ('animal form', () => const AnimalFormScreen()),
    ('health record form', () => const HealthFormScreen()),
    ('activity form', () => const ActivityFormScreen()),
    ('finance form', () => const FinancialFormScreen()),
    ('scanner', () => const ScannerScreen()),
  ];

  for (final (name, build) in secondary) {
    group(name, () {
      testWidgets('tap targets are at least 48 dp and labelled', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pumpScreen(tester, build(), repos: stubRepositories());
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      });

      testWidgets('text has enough contrast', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpScreen(tester, build(), repos: stubRepositories());
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });

      testWidgets('text at 200 % does not overflow', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2.0;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await pumpScreen(tester, build(), repos: stubRepositories());
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    });
  }
}
