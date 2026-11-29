import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/l10n/app_localizations_en.dart';
import 'package:anitec_flutter/livestock/domain/livestock.dart';
import 'package:anitec_flutter/scanner/presentation/camera_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'scanner_support.dart';

final _en = AppLocalizationsEn();

Future<void> _scan(
  WidgetTester tester,
  ScannerHarness harness,
  String code,
) async {
  harness.camera.onCode(code);
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String code) async {
  await tester.enterText(find.byType(TextField), code);
  await tester.tap(find.widgetWithText(FilledButton, _en.scannerLookup));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('starts with the camera, the hint and the manual field', (
    tester,
  ) async {
    final harness = await pumpScanner(tester);

    expect(find.text(_en.scannerTitle), findsOneWidget);
    expect(find.text('camera preview'), findsOneWidget);
    expect(find.text(_en.scannerHint), findsOneWidget);
    // Shown over the preview until the camera starts, which is while the system asks for the permission.
    expect(find.text(_en.scannerPermission), findsOneWidget);
    expect(find.text(_en.scannerManualTitle), findsOneWidget);
    expect(find.text(_en.scannerManualLabel), findsOneWidget);
    // The cached animals are refreshed in the background, best effort.
    verify(harness.livestock.refresh).called(1);
  });

  group('scanning', () {
    testWidgets('a known tag shows the animal and opens its record', (
      tester,
    ) async {
      final harness = await pumpScanner(tester);

      await _scan(tester, harness, 'AN-001');

      expect(find.text(_en.scannerFound), findsOneWidget);
      expect(find.text('Luna'), findsOneWidget);
      expect(find.text('AN-001 · Bovino · Holstein'), findsOneWidget);
      expect(find.text(_en.scannerStatusHealthy), findsOneWidget);
      expect(find.text('camera preview'), findsNothing);

      await tester.tap(find.text(_en.scannerOpen));
      await tester.pumpAndSettle();
      expect(find.text('animal record 11'), findsOneWidget);
      expect(harness.location, '/animal-detail/11');
    });

    testWidgets('a veterinarian opens the patient history', (tester) async {
      final harness = await pumpScanner(tester, veterinarian: true);

      await _scan(tester, harness, 'AN-002');
      await tester.tap(find.text(_en.scannerOpen));
      await tester.pumpAndSettle();

      expect(find.text('patient history 12'), findsOneWidget);
      expect(find.text(_en.scannerStatusInTreatment), findsNothing);
    });

    testWidgets('a link or a code in another case still finds the tag', (
      tester,
    ) async {
      final harness = await pumpScanner(tester);

      await _scan(tester, harness, 'https://anitec.app/animals/an-002');

      expect(find.text('Mora'), findsOneWidget);
      expect(find.text(_en.scannerStatusInTreatment), findsOneWidget);
    });

    testWidgets('an unknown code says so, with the code, and can be retried', (
      tester,
    ) async {
      final harness = await pumpScanner(tester);

      await _scan(tester, harness, '  XX-999 ');

      expect(find.text(_en.scannerNotFound('XX-999')), findsOneWidget);
      expect(find.text(_en.scannerOpen), findsNothing);

      await tester.tap(find.text(_en.scannerAgain));
      await tester.pumpAndSettle();

      expect(find.text('camera preview'), findsOneWidget);
      expect(find.text(_en.scannerNotFound('XX-999')), findsNothing);
      await _scan(tester, harness, 'AN-001');
      expect(find.text('Luna'), findsOneWidget);
    });

    testWidgets('the camera sees a code many times: only the first counts', (
      tester,
    ) async {
      final harness = await pumpScanner(tester);

      await _scan(tester, harness, 'AN-001');
      await _scan(tester, harness, 'AN-002');
      await _scan(tester, harness, 'XX-999');

      expect(find.text('Luna'), findsOneWidget);
      expect(find.text('Mora'), findsNothing);
    });

    testWidgets('a blank code is ignored', (tester) async {
      final harness = await pumpScanner(tester);

      await _scan(tester, harness, '   ');

      expect(find.text('camera preview'), findsOneWidget);
      expect(find.text(_en.scannerFound), findsNothing);
    });

    testWidgets('only the animals of the cache are found', (tester) async {
      final harness = await pumpScanner(
        tester,
        animals: const [luna],
        veterinarian: true,
      );

      await _scan(tester, harness, 'AN-002');

      expect(find.text(_en.scannerNotFound('AN-002')), findsOneWidget);
    });

    testWidgets('works without a connection', (tester) async {
      final harness = await pumpScanner(
        tester,
        refresh: () async => throw const AppException(NetworkError()),
      );

      await _scan(tester, harness, 'AN-001');

      expect(find.text('Luna'), findsOneWidget);
    });

    testWidgets('an animal without species or breed shows just its tag', (
      tester,
    ) async {
      final harness = await pumpScanner(
        tester,
        animals: const [
          Animal(id: 5, name: 'Sola', status: '', herdId: 1, tag: 'T-5'),
        ],
      );

      await _scan(tester, harness, 'T-5');

      expect(find.text('T-5'), findsOneWidget);
      // An unknown status has no tag instead of raw text.
      expect(find.text(_en.scannerStatusHealthy), findsNothing);
    });
  });

  group('typing the code', () {
    testWidgets('looks up the typed tag', (tester) async {
      await pumpScanner(tester);

      await _type(tester, ' an-002 ');

      expect(find.text('Mora'), findsOneWidget);
    });

    testWidgets('the keyboard search key looks it up too', (tester) async {
      await pumpScanner(tester);

      await tester.enterText(find.byType(TextField), 'AN-001');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.text('Luna'), findsOneWidget);
    });

    testWidgets('an empty field does nothing', (tester) async {
      await pumpScanner(tester);

      await _type(tester, '   ');

      expect(find.text('camera preview'), findsOneWidget);
    });

    testWidgets('replaces the result on screen and Scan again clears it', (
      tester,
    ) async {
      final harness = await pumpScanner(tester);
      await _scan(tester, harness, 'AN-001');

      await _type(tester, 'AN-002');
      expect(find.text('Mora'), findsOneWidget);
      expect(find.text('Luna'), findsNothing);

      await _type(tester, 'nope');
      expect(find.text(_en.scannerNotFound('nope')), findsOneWidget);

      await tester.tap(find.text(_en.scannerAgain));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '',
      );
      expect(find.text('camera preview'), findsOneWidget);
    });
  });

  group('camera permission', () {
    testWidgets('a refused permission says so and can be asked again', (
      tester,
    ) async {
      final harness = await pumpScanner(tester);
      expect(harness.camera.builds, 1);

      harness.camera.onFailure(CameraFailure.permissionDenied);
      await tester.pumpAndSettle();

      expect(find.text(_en.scannerDenied), findsOneWidget);
      expect(find.text('camera preview'), findsNothing);

      // Typing the code works without the camera.
      await _type(tester, 'AN-001');
      expect(find.text('Luna'), findsOneWidget);
      await tester.tap(find.text(_en.scannerAgain));
      await tester.pumpAndSettle();
      expect(find.text(_en.scannerDenied), findsOneWidget);

      await tester.tap(find.text(_en.scannerGrant));
      await tester.pumpAndSettle();
      expect(find.text('camera preview'), findsOneWidget);
      expect(find.text(_en.scannerDenied), findsNothing);
      expect(harness.camera.builds, greaterThan(1));
    });

    testWidgets('a device without a camera offers only the manual field', (
      tester,
    ) async {
      final harness = await pumpScanner(tester);

      harness.camera.onFailure(CameraFailure.unavailable);
      await tester.pumpAndSettle();

      expect(find.text(_en.scannerUnavailable), findsOneWidget);
      expect(find.text(_en.scannerGrant), findsNothing);
      await _type(tester, 'AN-002');
      expect(find.text('Mora'), findsOneWidget);
    });
  });

  testWidgets('texts follow the language', (tester) async {
    final harness = await pumpScanner(tester, locale: const Locale('es'));

    expect(find.text('Escanear arete'), findsOneWidget);
    expect(find.text('O escribe el código'), findsOneWidget);
    await _scan(tester, harness, 'AN-001');
    expect(find.text('Animal encontrado'), findsOneWidget);
    expect(find.text('Saludable'), findsOneWidget);
    expect(find.text('Abrir ficha'), findsOneWidget);
    await tester.tap(find.text('Escanear de nuevo'));
    await tester.pumpAndSettle();
    await _scan(tester, harness, 'ZZ');
    expect(
      find.text('No hay ningún animal con el código "ZZ" en tus registros.'),
      findsOneWidget,
    );
  });
}
