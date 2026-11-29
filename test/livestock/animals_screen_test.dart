import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/livestock/domain/livestock.dart';
import 'package:anitec_flutter/livestock/presentation/animals_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';

const _corrals = [
  Corral(id: 10, name: 'Norte', herdId: 1),
  Corral(id: 20, name: 'Sur', herdId: 2),
];

const _herdAnimals = [
  Animal(
    id: 1,
    tag: 'A-001',
    name: 'Luna',
    species: 'Bovino',
    status: 'Observacion',
    herdId: 1,
    corralId: 10,
  ),
  Animal(
    id: 2,
    tag: 'A-002',
    name: 'Mora',
    species: 'Ovino',
    status: 'Saludable',
    herdId: 1,
    corralId: 10,
  ),
  Animal(
    id: 3,
    tag: 'A-003',
    name: 'Tita',
    species: 'Bovino',
    status: 'En tratamiento',
    herdId: 2,
    corralId: 20,
  ),
  Animal(id: 4, tag: 'A-004', name: 'Vieja', status: 'Archivado', herdId: 1),
  Animal(
    id: -1,
    tag: 'A-NEW',
    name: 'Pendiente',
    status: 'Saludable',
    herdId: 1,
  ),
];

void main() {
  late StubRepos repos;

  setUpAll(() {
    registerFallbackValue(<int>[]);
  });

  setUp(() {
    repos = stubRepositories();
    when(repos.livestock.watchAnimals)
        .thenAnswer((_) => Stream.value(_herdAnimals));
    when(repos.livestock.watchCorrals)
        .thenAnswer((_) => Stream.value(_corrals));
  });

  Future<void> open(WidgetTester tester, {double height = 2400}) async {
    await pumpScreen(
      tester,
      const AnimalsScreen(),
      repos: repos,
      height: height,
    );
    await tester.pumpAndSettle();
  }

  group('list', () {
    testWidgets('shows the active animals with their localized status', (
      tester,
    ) async {
      await open(tester);

      expect(find.text('Luna'), findsOneWidget);
      expect(find.text('Mora'), findsOneWidget);
      expect(find.text('Tita'), findsOneWidget);
      expect(find.text('Vieja'), findsNothing);
      expect(find.text('Under observation'), findsOneWidget);
      expect(find.text('Healthy'), findsWidgets);
      expect(find.text('In treatment'), findsOneWidget);
      // The API values are never shown raw.
      expect(find.text('Observacion'), findsNothing);
      expect(find.text('Saludable'), findsNothing);
      expect(find.text('4 of 4 animals'), findsOneWidget);
      expect(find.text('New animal'), findsOneWidget);
    });

    testWidgets('names the place of each animal', (tester) async {
      await open(tester);

      expect(find.text('Cattle · Los Pinos · Norte'), findsOneWidget);
      expect(find.text('Sheep · Los Pinos · Norte'), findsOneWidget);
      expect(find.text('Cattle · El Roble · Sur'), findsOneWidget);
    });

    testWidgets('an animal waiting to sync is marked', (tester) async {
      await open(tester);

      expect(find.text('Pending sync'), findsOneWidget);
    });

    testWidgets('speaks Spanish when the language is Spanish', (tester) async {
      await pumpScreen(
        tester,
        const AnimalsScreen(),
        repos: repos,
        locale: const Locale('es'),
      );
      await tester.pumpAndSettle();

      expect(find.text('En observación'), findsOneWidget);
      expect(find.text('Nuevo animal'), findsOneWidget);
      expect(find.text('4 de 4 animales'), findsOneWidget);
    });

    testWidgets('an empty cache says there are no animals', (tester) async {
      when(repos.livestock.watchAnimals)
          .thenAnswer((_) => Stream.value(const []));

      await open(tester);

      expect(find.text('No animals registered yet.'), findsOneWidget);
      expect(find.text('New animal'), findsOneWidget);
    });
  });

  group('search and filters', () {
    testWidgets('the search narrows the list and says when nothing matches', (
      tester,
    ) async {
      await open(tester);

      await tester.enterText(find.byType(TextField), 'luna');
      await tester.pumpAndSettle();
      expect(find.text('Luna'), findsOneWidget);
      expect(find.text('Mora'), findsNothing);
      expect(find.text('1 of 4 animals'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No animals match your search.'), findsOneWidget);
    });

    testWidgets('the status filter keeps one status', (tester) async {
      await open(tester);

      await tester.tap(find.text('Filters'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All statuses'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('In treatment').last);
      await tester.pumpAndSettle();

      expect(find.text('Tita'), findsOneWidget);
      expect(find.text('Luna'), findsNothing);
      expect(find.text('Filters (1)'), findsOneWidget);

      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();
      expect(find.text('Luna'), findsOneWidget);
    });

    testWidgets('the farm filter keeps the animals of one farm', (
      tester,
    ) async {
      await open(tester);

      await tester.tap(find.text('Filters'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All farms'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('El Roble').last);
      await tester.pumpAndSettle();

      expect(find.text('Tita'), findsOneWidget);
      expect(find.text('Luna'), findsNothing);
      expect(find.text('1 of 4 animals'), findsOneWidget);
    });

    testWidgets('the archived tab lists only the archived animals', (
      tester,
    ) async {
      await open(tester);

      await tester.tap(find.text('Archived (1)'));
      await tester.pumpAndSettle();

      expect(find.text('Vieja'), findsOneWidget);
      expect(find.text('Luna'), findsNothing);
      expect(find.text('Archived'), findsWidgets);
    });

    testWidgets('an empty archive says so', (tester) async {
      when(repos.livestock.watchAnimals)
          .thenAnswer((_) => Stream.value([_herdAnimals.first]));
      await open(tester);

      await tester.tap(find.text('Archived (0)'));
      await tester.pumpAndSettle();

      expect(find.text('There are no archived animals.'), findsOneWidget);
    });
  });

  group('selection and bulk actions', () {
    Future<void> select(WidgetTester tester, String name) async {
      await tester.longPress(find.text(name));
      await tester.pumpAndSettle();
    }

    testWidgets('a long press selects and the bar replaces the search', (
      tester,
    ) async {
      await open(tester);

      await select(tester, 'Luna');

      expect(find.text('1 selected'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('New animal'), findsNothing);

      await tester.tap(find.text('Mora'));
      await tester.pumpAndSettle();
      expect(find.text('2 selected'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear selection'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('an animal waiting to sync cannot be selected', (tester) async {
      await open(tester);

      await select(tester, 'Pendiente');

      expect(find.textContaining('selected'), findsNothing);
    });

    testWidgets('select all takes every animal that can be changed', (
      tester,
    ) async {
      await open(tester);
      await select(tester, 'Luna');

      await tester.tap(find.byTooltip('Select all'));
      await tester.pumpAndSettle();

      // Luna, Mora and Tita; the one waiting to sync stays out.
      expect(find.text('3 selected'), findsOneWidget);
    });

    testWidgets('archiving asks first and then sends the ids', (tester) async {
      when(() => repos.livestock.updateAnimalsStatus(any(), any()))
          .thenAnswer((_) async => const []);
      await open(tester);
      await select(tester, 'Luna');
      await tester.tap(find.text('Mora'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Archive selected'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Archive 2 animals?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Archive'));
      await tester.pumpAndSettle();

      verify(() => repos.livestock.updateAnimalsStatus([1, 2], 'Archivado'))
          .called(1);
      expect(
        find.text('Archived. You can find it under Archived.'),
        findsOneWidget,
      );
      expect(find.textContaining('selected'), findsNothing);
    });

    testWidgets('changing the status picks one and sends the Spanish value', (
      tester,
    ) async {
      when(() => repos.livestock.updateAnimalsStatus(any(), any()))
          .thenAnswer((_) async => const []);
      await open(tester);
      await select(tester, 'Luna');

      await tester.tap(find.byTooltip('Change status'));
      await tester.pumpAndSettle();
      expect(find.text('Set status for selected animals'), findsOneWidget);
      await tester.tap(find.text('Sold'));
      await tester.pumpAndSettle();
      expect(find.text('Mark 1 animals as Sold?'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      verify(() => repos.livestock.updateAnimalsStatus([1], 'Vendido'))
          .called(1);
      expect(find.text('Changes saved.'), findsOneWidget);
    });

    testWidgets('deleting asks first and then sends the ids', (tester) async {
      when(() => repos.livestock.deleteAnimals(any())).thenAnswer((_) async {});
      await open(tester);
      await select(tester, 'Tita');

      await tester.tap(find.byTooltip('Delete selected'));
      await tester.pumpAndSettle();
      expect(
        find.text('Delete 1 animals? This cannot be undone.'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      verify(() => repos.livestock.deleteAnimals([3])).called(1);
      expect(find.text('Deleted.'), findsOneWidget);
    });

    testWidgets('cancelling the confirmation changes nothing', (tester) async {
      await open(tester);
      await select(tester, 'Tita');

      await tester.tap(find.byTooltip('Delete selected'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      verifyNever(() => repos.livestock.deleteAnimals(any()));
      expect(find.text('1 selected'), findsOneWidget);
    });

    testWidgets('without a connection the bulk action shows the message', (
      tester,
    ) async {
      when(() => repos.livestock.deleteAnimals(any()))
          .thenThrow(const AppException(NetworkError()));
      await open(tester);
      await select(tester, 'Tita');

      await tester.tap(find.byTooltip('Delete selected'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Could not reach the server. Check your connection and try again.',
        ),
        findsOneWidget,
      );
      // The selection stays so the user can try again.
      expect(find.text('1 selected'), findsOneWidget);
    });
  });

  group('refresh', () {
    testWidgets('refreshes when opened and when pulled down', (tester) async {
      await open(tester, height: 800);
      verify(repos.livestock.refresh).called(1);

      await tester.fling(find.text('Luna'), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();

      verify(repos.livestock.refresh).called(1);
    });

    testWidgets('a failed refresh shows the message and keeps the list', (
      tester,
    ) async {
      when(repos.livestock.refresh)
          .thenThrow(const AppException(ServerError(500)));

      await open(tester);

      expect(
        find.text('The server had a problem. Please try again later.'),
        findsOneWidget,
      );
      expect(find.text('Luna'), findsOneWidget);
    });
  });
}
