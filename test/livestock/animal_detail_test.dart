import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/livestock/domain/livestock.dart';
import 'package:anitec_flutter/livestock/livestock_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';
import 'pump_routes.dart';

const _luna = Animal(
  id: 1,
  tag: 'A-001',
  name: 'Luna',
  species: 'Bovino',
  breed: 'Holstein',
  gender: 'Hembra',
  status: 'Observacion',
  herdId: 1,
  corralId: 10,
  weight: 410.5,
  birthDate: '2024-03-01',
  source: 'Comprado',
  ageRange: 'Adulto',
  version: 3,
);

const _animals = [
  _luna,
  Animal(id: 2, name: 'Vieja', status: 'Archivado', herdId: 1, version: 2),
  Animal(id: -1, name: 'Pendiente', status: 'Saludable', herdId: 1),
];

void main() {
  late StubRepos repos;

  setUp(() {
    repos = stubRepositories();
    when(repos.livestock.watchAnimals)
        .thenAnswer((_) => Stream.value(_animals));
    when(repos.livestock.watchCorrals).thenAnswer(
      (_) => Stream.value(const [Corral(id: 10, name: 'Norte', herdId: 1)]),
    );
  });

  Future<GoRouter> open(
    WidgetTester tester,
    int id, {
    Locale locale = const Locale('en'),
  }) async {
    final router = await pumpRoutes(tester, repos: repos, locale: locale);
    await openRoute(tester, router, animalDetailLocation(id));
    return router;
  }

  testWidgets('shows the record with localized values', (tester) async {
    await open(tester, 1);

    expect(find.text('Animal record'), findsOneWidget);
    expect(find.text('A-001'), findsOneWidget);
    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('Cattle'), findsOneWidget);
    expect(find.text('Holstein'), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);
    expect(find.text('2024-03-01'), findsOneWidget);
    expect(find.text('410.5 kg'), findsOneWidget);
    expect(find.text('Under observation'), findsOneWidget);
    expect(find.text('Los Pinos'), findsOneWidget);
    expect(find.text('Norte'), findsOneWidget);
    expect(find.text('Purchased'), findsOneWidget);
    expect(find.text('Adult'), findsOneWidget);
    expect(find.text('No photo'), findsOneWidget);
    // The API values are never shown raw.
    expect(find.text('Observacion'), findsNothing);
    expect(find.text('Hembra'), findsNothing);
  });

  testWidgets('speaks Spanish', (tester) async {
    await open(tester, 1, locale: const Locale('es'));

    expect(find.text('Ficha técnica del animal'), findsOneWidget);
    expect(find.text('En observación'), findsOneWidget);
    expect(find.text('Bovino'), findsOneWidget);
    expect(find.text('Hembra'), findsOneWidget);
  });

  testWidgets('an animal that is not in the cache says so', (tester) async {
    await open(tester, 99);

    expect(find.text('This animal is not available.'), findsOneWidget);
  });

  testWidgets('an animal waiting to sync is marked and cannot be changed', (
    tester,
  ) async {
    await open(tester, -1);

    expect(find.text('Pending sync'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Delete'), findsNothing);
    expect(find.text('Archive'), findsNothing);
  });

  testWidgets('a veterinarian only reads the record', (tester) async {
    final router = await pumpRoutes(
      tester,
      repos: repos,
      session: veterinarianSession,
    );
    await openRoute(tester, router, animalDetailLocation(1));

    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('Edit opens the form of that animal', (tester) async {
    await open(tester, 1);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit animal'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Luna'), findsOneWidget);
  });

  testWidgets('archiving asks first and sends the version it started from', (
    tester,
  ) async {
    when(() => repos.livestock.updateAnimalStatus(any(), any(), any()))
        .thenAnswer((_) async => _luna);
    await open(tester, 1);

    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Archive Luna?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Archive'));
    await tester.pumpAndSettle();

    verify(() => repos.livestock.updateAnimalStatus(1, 'Archivado', 3))
        .called(1);
    expect(
      find.text('Archived. You can find it under Archived.'),
      findsOneWidget,
    );
  });

  testWidgets('an archived animal can be restored as healthy', (tester) async {
    when(() => repos.livestock.updateAnimalStatus(any(), any(), any()))
        .thenAnswer((_) async => _luna);
    await open(tester, 2);

    expect(find.text('Archive'), findsNothing);
    await tester.tap(find.text('Restore to the herd'));
    await tester.pumpAndSettle();

    verify(() => repos.livestock.updateAnimalStatus(2, 'Saludable', 2))
        .called(1);
    expect(find.text('Restored to the herd as healthy.'), findsOneWidget);
  });

  testWidgets('deleting asks first, sends the version and goes back', (
    tester,
  ) async {
    when(() => repos.livestock.deleteAnimal(any(), any()))
        .thenAnswer((_) async {});
    await open(tester, 1);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Luna? This cannot be undone.'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    verify(() => repos.livestock.deleteAnimal(1, 3)).called(1);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('a delete that fails shows the message and stays', (
    tester,
  ) async {
    when(() => repos.livestock.deleteAnimal(any(), any()))
        .thenThrow(const AppException(OutOfDateError(currentVersion: 4)));
    await open(tester, 1);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'This item was changed somewhere else. Review the new version before saving.',
      ),
      findsOneWidget,
    );
    expect(find.text('Animal record'), findsOneWidget);
  });
}
