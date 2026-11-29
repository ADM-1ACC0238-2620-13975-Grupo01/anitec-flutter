import 'package:anitec_flutter/app/router_paths.dart';
import 'package:anitec_flutter/core/designsystem/theme.dart';
import 'package:anitec_flutter/core/session/session_controller.dart';
import 'package:anitec_flutter/l10n/app_localizations.dart';
import 'package:anitec_flutter/livestock/domain/livestock.dart';
import 'package:anitec_flutter/livestock/livestock_providers.dart';
import 'package:anitec_flutter/scanner/presentation/camera_view.dart';
import 'package:anitec_flutter/scanner/scanner_providers.dart';
import 'package:anitec_flutter/scanner/scanner_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';

const luna = Animal(
  id: 11,
  name: 'Luna',
  status: 'Saludable',
  herdId: 1,
  tag: 'AN-001',
  species: 'Bovino',
  breed: 'Holstein',
);

const mora = Animal(
  id: 12,
  name: 'Mora',
  status: 'En tratamiento',
  herdId: 1,
  tag: 'AN-002',
  species: 'Ovino',
);

/// The camera of a test: it shows a box and lets the test send codes and failures.
class FakeCamera {
  int builds = 0;
  late ValueChanged<String> onCode;
  late ValueChanged<CameraFailure> onFailure;

  Widget build(
    BuildContext context, {
    required ValueChanged<String> onCode,
    required ValueChanged<CameraFailure> onFailure,
    required Widget placeholder,
  }) {
    builds++;
    this.onCode = onCode;
    this.onFailure = onFailure;
    return Column(children: [const Text('camera preview'), placeholder]);
  }
}

class ScannerHarness {
  ScannerHarness._(this.camera, this.livestock, this.router);

  final FakeCamera camera;
  final MockLivestockRepository livestock;
  final GoRouter router;

  String get location {
    final configuration = router.routerDelegate.currentConfiguration;
    final top = configuration.last;
    return top is ImperativeRouteMatch
        ? top.matches.uri.toString()
        : configuration.uri.toString();
  }
}

/// The scanner in a real router over a fake camera and a cache holding [animals]. The record screens
/// of other modules are stood in by plain texts at their literal paths.
Future<ScannerHarness> pumpScanner(
  WidgetTester tester, {
  List<Animal> animals = const [luna, mora],
  bool veterinarian = false,
  Locale locale = const Locale('en'),
  Future<void> Function()? refresh,
}) async {
  tester.view.physicalSize = const Size(420, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final camera = FakeCamera();
  final livestock = MockLivestockRepository();
  when(livestock.watchAnimals).thenAnswer((_) => Stream.value(animals));
  when(livestock.refresh).thenAnswer((_) => (refresh ?? () async {})());
  final router = GoRouter(
    initialLocation: '/more',
    routes: [
      GoRoute(
        path: '/more',
        builder: (context, state) => const Scaffold(body: Text('More tab')),
      ),
      GoRoute(
        path: '/animal-detail/:id',
        builder: (context, state) =>
            Scaffold(body: Text('animal record ${state.pathParameters['id']}')),
      ),
      GoRoute(
        path: '/patient-history/:id',
        builder: (context, state) => Scaffold(
          body: Text('patient history ${state.pathParameters['id']}'),
        ),
      ),
      ...scannerRoutes,
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionControllerProvider.overrideWith(
          () => SignedInSessionController(
            veterinarian ? veterinarianSession : rancherSession,
          ),
        ),
        livestockRepositoryProvider.overrideWithValue(livestock),
        cameraViewBuilderProvider.overrideWithValue(camera.build),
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
  router.push(Routes.scanner);
  await tester.pumpAndSettle();
  return ScannerHarness._(camera, livestock, router);
}
