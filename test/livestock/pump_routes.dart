import 'dart:typed_data';

import 'package:anitec_flutter/core/designsystem/theme.dart';
import 'package:anitec_flutter/core/session/session_controller.dart';
import 'package:anitec_flutter/core/session/user_session.dart';
import 'package:anitec_flutter/l10n/app_localizations.dart';
import 'package:anitec_flutter/livestock/data/animal_photo_picker.dart';
import 'package:anitec_flutter/livestock/livestock_providers.dart';
import 'package:anitec_flutter/livestock/livestock_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';

/// A photo picker that answers with what the test says.
class FakePhotoPicker implements AnimalPhotoPicker {
  FakePhotoPicker(this.result);

  PhotoPick result;
  final List<PhotoSource> asked = [];

  @override
  Future<PhotoPick> pick(PhotoSource source) async {
    asked.add(source);
    return result;
  }
}

/// A tiny valid photo (a transparent PNG), enough for the preview widget.
final Uint8List onePixelPhoto = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

/// The livestock routes over a home page, signed in as [session]. Returns the router to push locations.
Future<GoRouter> pumpRoutes(
  WidgetTester tester, {
  required StubRepos repos,
  UserSession session = rancherSession,
  List<Override> overrides = const [],
  FakePhotoPicker? picker,
  Locale locale = const Locale('en'),
}) async {
  useTallScreen(tester);
  final base = await baseOverrides(repos: repos);
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(body: Text('home')),
      ),
      ...livestockRoutes,
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...base,
        sessionControllerProvider.overrideWith(
          () => SignedInSessionController(session),
        ),
        animalPhotoPickerProvider.overrideWithValue(
          picker ??
              FakePhotoPicker(
                const PhotoPick.failed(PhotoPickFailure.cancelled),
              ),
        ),
        ...overrides,
      ],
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
  await tester.pumpAndSettle();
  return router;
}

/// Opens [location] over the home page.
Future<void> openRoute(
  WidgetTester tester,
  GoRouter router,
  String location,
) async {
  router.push(location);
  await tester.pumpAndSettle();
}

/// Sets what the photo picker answers in a test that passed `FakePhotoPicker` as an override.
const noPhoto = PhotoPick.failed(PhotoPickFailure.cancelled);

/// Opens the dropdown of [label] and picks [option] (its text).
Future<void> choose(WidgetTester tester, String label, String option) async {
  await tester.ensureVisible(find.text(label));
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(option).last);
  await tester.pumpAndSettle();
}
