import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/livestock/domain/livestock.dart';
import 'package:anitec_flutter/livestock/domain/livestock_drafts.dart';
import 'package:anitec_flutter/livestock/livestock_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';
import 'pump_routes.dart';

const _herds = [
  Herd(
    id: 1,
    name: 'Los Pinos',
    location: 'Cusco',
    owner: 'Ana Pérez',
    ownerId: 7,
    veterinarianId: 9,
    mainType: 'Bovino',
  ),
  Herd(
    id: 2,
    name: 'El Roble',
    location: 'Puno',
    owner: 'Ana Pérez',
    ownerId: 7,
    mainType: 'Aves',
  ),
];

const _corrals = [
  Corral(id: 10, name: 'Norte', herdId: 1),
  Corral(id: 11, name: 'Vacío', herdId: 1),
];

const _animals = [
  Animal(id: 1, name: 'Luna', status: 'Saludable', herdId: 1, corralId: 10),
  Animal(id: 2, name: 'Mora', status: 'Saludable', herdId: 1, corralId: 10),
  Animal(id: 3, name: 'Vieja', status: 'Archivado', herdId: 1, corralId: 10),
];

void main() {
  late StubRepos repos;

  setUpAll(() {
    registerFallbackValue(
      const HerdDraft(
        name: '',
        location: '',
        owner: '',
        ownerId: 0,
        mainType: '',
      ),
    );
    registerFallbackValue(const CorralDraft(name: '', herdId: 0));
  });

  setUp(() {
    repos = stubRepositories();
    when(repos.livestock.watchHerds).thenAnswer((_) => Stream.value(_herds));
    when(repos.livestock.watchCorrals)
        .thenAnswer((_) => Stream.value(_corrals));
    when(repos.livestock.watchAnimals)
        .thenAnswer((_) => Stream.value(_animals));
  });

  group('farms', () {
    Future<GoRouter> openList(WidgetTester tester) async {
      final router = await pumpRoutes(tester, repos: repos);
      await openRoute(tester, router, LivestockPaths.herds);
      return router;
    }

    testWidgets('lists the farms with their counters', (tester) async {
      await openList(tester);

      expect(find.text('Farms'), findsOneWidget);
      expect(find.text('Los Pinos'), findsOneWidget);
      expect(find.text('El Roble'), findsOneWidget);
      expect(find.text('Cattle'), findsOneWidget);
      expect(find.text('Poultry'), findsOneWidget);
      expect(find.textContaining('Cusco', findRichText: true), findsOneWidget);
      expect(
        find.textContaining('2 corrals', findRichText: true),
        findsOneWidget,
      );
      // The archived animal is not counted.
      expect(
        find.textContaining('2 animals', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('0 corrals', findRichText: true),
        findsOneWidget,
      );
      verify(repos.livestock.refresh).called(1);
    });

    testWidgets('an empty cache says there are no farms', (tester) async {
      when(repos.livestock.watchHerds)
          .thenAnswer((_) => Stream.value(const []));
      await openList(tester);

      expect(find.text('No farms registered yet.'), findsOneWidget);
      expect(find.text('New farm'), findsOneWidget);
    });

    testWidgets('a farm with corrals or animals cannot be deleted', (
      tester,
    ) async {
      await openList(tester);

      await tester.tap(find.text('Delete').first);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'This farm still has corrals or animals. Move or delete them first.',
        ),
        findsOneWidget,
      );
      verifyNever(() => repos.livestock.deleteHerd(any()));
    });

    testWidgets('an empty farm is deleted after confirming', (tester) async {
      when(() => repos.livestock.deleteHerd(any())).thenAnswer((_) async {});
      await openList(tester);

      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      expect(find.text('Delete the farm El Roble?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      verify(() => repos.livestock.deleteHerd(2)).called(1);
      expect(find.text('Deleted.'), findsOneWidget);
    });

    testWidgets('a delete without connection shows the message', (
      tester,
    ) async {
      when(() => repos.livestock.deleteHerd(any()))
          .thenThrow(const AppException(NetworkError()));
      await openList(tester);

      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Could not reach the server. Check your connection and try again.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('adds a farm owned by the signed-in rancher', (tester) async {
      HerdDraft? sent;
      when(() => repos.livestock.createHerd(any())).thenAnswer((call) async {
        sent = call.positionalArguments.first as HerdDraft;
        return _herds.first;
      });
      final router = await openList(tester);
      await openRoute(tester, router, herdNewLocation);

      expect(find.text('New farm'), findsWidgets);
      // The owner starts as the name of the signed-in user.
      expect(find.widgetWithText(TextField, 'Ana Pérez'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Farm name'),
        ' La Nube ',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Location'),
        'Cajamarca',
      );
      await choose(tester, 'Main livestock', 'Sheep');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(sent!.toJson(), {
        'name': 'La Nube',
        'location': 'Cajamarca',
        'owner': 'Ana Pérez',
        'ownerId': 7,
        'veterinarianId': null,
        'mainType': 'Ovino',
      });
      expect(find.text('Changes saved.'), findsOneWidget);
      expect(find.text('Farms'), findsOneWidget);
    });

    testWidgets('an incomplete farm shows the errors', (tester) async {
      final router = await openList(tester);
      await openRoute(tester, router, herdNewLocation);

      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.text('This field is required'), findsNWidgets(2));
      verifyNever(() => repos.livestock.createHerd(any()));
    });

    testWidgets('editing keeps the owner and the veterinarian of the farm', (
      tester,
    ) async {
      HerdDraft? sent;
      when(() => repos.livestock.updateHerd(any(), any()))
          .thenAnswer((call) async {
            sent = call.positionalArguments[1] as HerdDraft;
            return _herds.first;
          });
      final router = await openList(tester);
      await openRoute(tester, router, herdEditLocation(1));

      expect(find.text('Edit farm'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Los Pinos'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Los Pinos'),
        'Los Pinos II',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      verify(() => repos.livestock.updateHerd(1, any())).called(1);
      expect(sent!.name, 'Los Pinos II');
      expect(sent!.ownerId, 7);
      expect(sent!.veterinarianId, 9);
      expect(sent!.mainType, 'Bovino');
    });

    testWidgets('a farm that is gone closes the form', (tester) async {
      final router = await openList(tester);
      await openRoute(tester, router, herdEditLocation(99));

      expect(find.text('Farms'), findsOneWidget);
      expect(find.text('Edit farm'), findsNothing);
    });

    testWidgets('a failed save shows the message and keeps the form', (
      tester,
    ) async {
      when(() => repos.livestock.updateHerd(any(), any()))
          .thenThrow(const AppException(ServerError(500)));
      final router = await openList(tester);
      await openRoute(tester, router, herdEditLocation(1));

      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(
        find.text('The server had a problem. Please try again later.'),
        findsOneWidget,
      );
      expect(find.text('Edit farm'), findsOneWidget);
    });
  });

  group('corrals', () {
    Future<GoRouter> openList(WidgetTester tester) async {
      final router = await pumpRoutes(tester, repos: repos);
      await openRoute(tester, router, LivestockPaths.corrals);
      return router;
    }

    testWidgets('lists the corrals with their farm and animals', (
      tester,
    ) async {
      await openList(tester);

      expect(find.text('Corrals'), findsOneWidget);
      expect(find.text('Norte'), findsOneWidget);
      expect(find.text('Los Pinos'), findsNWidgets(2));
      expect(
        find.textContaining('2 animals', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('0 animals', findRichText: true),
        findsOneWidget,
      );
      verify(repos.livestock.refresh).called(1);
    });

    testWidgets('an empty cache says there are no corrals', (tester) async {
      when(repos.livestock.watchCorrals)
          .thenAnswer((_) => Stream.value(const []));
      await openList(tester);

      expect(find.text('No corrals registered yet.'), findsOneWidget);
    });

    testWidgets('deleting warns that its animals are left without a corral', (
      tester,
    ) async {
      when(() => repos.livestock.deleteCorral(any())).thenAnswer((_) async {});
      await openList(tester);

      await tester.tap(find.text('Delete').first);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Delete the corral Norte? Its 2 animals will be left without a corral.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      verify(() => repos.livestock.deleteCorral(10)).called(1);
    });

    testWidgets('an empty corral asks the simple question', (tester) async {
      when(() => repos.livestock.deleteCorral(any())).thenAnswer((_) async {});
      await openList(tester);

      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();

      expect(find.text('Delete the corral Vacío?'), findsOneWidget);
    });

    testWidgets('adds a corral to the first farm by default', (tester) async {
      CorralDraft? sent;
      when(() => repos.livestock.createCorral(any())).thenAnswer((call) async {
        sent = call.positionalArguments.first as CorralDraft;
        return _corrals.first;
      });
      final router = await openList(tester);
      await openRoute(tester, router, corralNewLocation);

      expect(find.text('New corral'), findsWidgets);
      await tester.enterText(
        find.widgetWithText(TextField, 'Corral name'),
        ' Oeste ',
      );
      await choose(tester, 'Farm', 'El Roble');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(sent!.toJson(), {'name': 'Oeste', 'herdId': 2});
      expect(find.text('Changes saved.'), findsOneWidget);
    });

    testWidgets('a corral needs a name', (tester) async {
      final router = await openList(tester);
      await openRoute(tester, router, corralNewLocation);

      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.text('This field is required'), findsOneWidget);
      verifyNever(() => repos.livestock.createCorral(any()));
    });

    testWidgets('without farms it asks to create one first', (tester) async {
      when(repos.livestock.watchHerds)
          .thenAnswer((_) => Stream.value(const []));
      final router = await openList(tester);
      await openRoute(tester, router, corralNewLocation);

      expect(find.text('Create a farm first to add corrals.'), findsOneWidget);
    });

    testWidgets('edits a corral', (tester) async {
      when(() => repos.livestock.updateCorral(any(), any()))
          .thenAnswer((_) async => _corrals.first);
      final router = await openList(tester);
      await openRoute(tester, router, corralEditLocation(10));

      expect(find.text('Edit corral'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Norte'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Norte'),
        'Norte 2',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      final sent =
          verify(() => repos.livestock.updateCorral(10, captureAny()))
                  .captured
                  .single
              as CorralDraft;
      expect(sent.name, 'Norte 2');
      expect(sent.herdId, 1);
    });
  });
}
