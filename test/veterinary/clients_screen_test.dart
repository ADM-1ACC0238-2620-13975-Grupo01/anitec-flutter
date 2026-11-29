import 'package:anitec_flutter/app/router_paths.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/veterinary/domain/available_rancher.dart';
import 'package:anitec_flutter/veterinary/presentation/patients_screen.dart';
import 'package:anitec_flutter/veterinary/veterinary_paths.dart';
import 'package:anitec_flutter/veterinary/veterinary_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';
import 'pump_helpers.dart';
import 'vet_fixtures.dart';

final _routes = <RouteBase>[
  GoRoute(
    path: Routes.animals,
    builder: (context, state) => const PatientsScreen(),
  ),
  ...veterinaryRoutes,
];

StubRepos _repos() {
  final repos = stubRepositories();
  stubVetCache(
    repos,
    clients: vetData.clients,
    herds: vetData.herds,
    animals: vetData.animals,
    events: vetData.events,
    activities: vetData.activities,
  );
  return repos;
}

/// The confirm button of the open dialog, not the button of the card behind it.
Finder inDialog(String label) => find.descendant(
  of: find.byType(AlertDialog),
  matching: find.widgetWithText(TextButton, label),
);

void main() {
  group('clients', () {
    Future<void> open(
      WidgetTester tester,
      StubRepos repos, {
      Locale locale = const Locale('en'),
    }) => pumpRouted(
      tester,
      repos: repos,
      initialLocation: clientsPath,
      routes: _routes,
      locale: locale,
    );

    testWidgets(
      'lists every client with its state and the action that fits it',
      (tester) async {
        await open(tester, _repos());

        expect(
          find.text('Clients'),
          findsNWidgets(2),
        ); // The app bar and the header.
        expect(
          find.text('Ranchers whose animals you look after.'),
          findsOneWidget,
        );
        expect(find.text('Ana Pérez'), findsOneWidget);
        expect(find.text('Beto'), findsOneWidget);
        expect(find.text('Carla'), findsOneWidget);
        // An accepted client is removed, a pending request is withdrawn, a revoked one is removed too.
        expect(find.text('Withdraw request'), findsOneWidget);
        expect(find.text('Remove client'), findsNWidgets(2));
        expect(find.text('View patients'), findsOneWidget);
        expect(find.text('Request access'), findsOneWidget);
      },
    );

    testWidgets('renders in Spanish', (tester) async {
      await open(tester, _repos(), locale: spanish);

      expect(find.text('Ganaderos cuyos animales atiendes.'), findsOneWidget);
      expect(find.text('Retirar solicitud'), findsOneWidget);
      expect(find.text('Quitar cliente'), findsNWidgets(2));
      expect(find.text('Ver pacientes'), findsOneWidget);
      expect(find.text('Solicitar acceso'), findsOneWidget);
      expect(find.text('Pendiente'), findsOneWidget);
    });

    testWidgets('says so when there are no clients', (tester) async {
      final repos = stubRepositories();
      stubVetCache(repos);
      await open(tester, repos);

      expect(
        find.text(
          'You have no clients yet. Ask a rancher for access to start.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('withdrawing a request asks first and then removes the link', (
      tester,
    ) async {
      final repos = _repos();
      when(() => repos.veterinary.removeClient(8)).thenAnswer((_) async {});
      await open(tester, repos);
      clearInteractions(repos.veterinary);

      await tester.tap(find.text('Withdraw request'));
      await tester.pumpAndSettle();
      expect(find.text('Withdraw your request to Beto?'), findsOneWidget);

      // Cancelling changes nothing.
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => repos.veterinary.removeClient(any()));

      await tester.tap(find.text('Withdraw request'));
      await tester.pumpAndSettle();
      await tester.tap(inDialog('Withdraw request'));
      await tester.pumpAndSettle();

      verify(() => repos.veterinary.removeClient(8)).called(1);
      // The farms, animals and records of the client leave the scope: everything is refreshed.
      verify(repos.veterinary.refresh).called(greaterThanOrEqualTo(1));
      verify(repos.livestock.refresh).called(greaterThanOrEqualTo(1));
    });

    testWidgets('removing an accepted client names what is lost', (
      tester,
    ) async {
      final repos = _repos();
      when(() => repos.veterinary.removeClient(7)).thenAnswer((_) async {});
      await open(tester, repos);

      await tester.tap(find.text('Remove client').first);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Remove Ana Pérez from your clients? You will stop seeing their farms, animals and records.',
        ),
        findsOneWidget,
      );
      await tester.tap(inDialog('Remove client'));
      await tester.pumpAndSettle();

      verify(() => repos.veterinary.removeClient(7)).called(1);
    });

    testWidgets('without a connection removing fails and says why', (
      tester,
    ) async {
      final repos = _repos();
      when(() => repos.veterinary.removeClient(8))
          .thenThrow(const AppException(NetworkError()));
      await open(tester, repos);
      clearInteractions(repos.livestock);

      await tester.tap(find.text('Withdraw request'));
      await tester.pumpAndSettle();
      await tester.tap(inDialog('Withdraw request'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Could not reach the server'), findsOneWidget);
      // Nothing changed on the server, so nothing is refreshed.
      verifyNever(repos.livestock.refresh);
      expect(find.text('Beto'), findsOneWidget);
    });

    testWidgets('"View patients" shows that client in the patients tab', (
      tester,
    ) async {
      await open(tester, _repos());

      await tester.tap(find.text('View patients'));
      await tester.pumpAndSettle();

      expect(find.text('Search by name, tag or breed'), findsOneWidget);
      expect(find.text('Luna'), findsOneWidget);
      expect(find.text('2 farms · 3 animals shown'), findsOneWidget);
    });

    testWidgets('the button asks a rancher for access', (tester) async {
      final repos = _repos();
      when(repos.veterinary.availableRanchers).thenAnswer((_) async => [carla]);
      await open(tester, repos);

      await tester.tap(find.text('Request access'));
      await tester.pumpAndSettle();

      expect(find.text('Carla Ruiz'), findsOneWidget);
    });

    test('has a row in the More tab for veterinarians only', () {
      final entry = veterinaryMoreEntries.single;

      expect(entry.id, 'veterinary-clients');
      expect(entry.roles.map((r) => r.apiValue), ['Veterinarian']);
    });
  });

  group('add client', () {
    const dario = AvailableRancher(id: 12, username: 'dario');

    Future<void> open(
      WidgetTester tester,
      StubRepos repos, {
      Locale locale = const Locale('en'),
    }) => pumpRouted(
      tester,
      repos: repos,
      initialLocation: addClientPath,
      routes: _routes,
      locale: locale,
    );

    testWidgets('lists the ranchers that can be asked', (tester) async {
      final repos = _repos();
      when(repos.veterinary.availableRanchers)
          .thenAnswer((_) async => [carla, dario]);
      await open(tester, repos);

      expect(
        find.text('Request access'),
        findsNWidgets(3),
      ); // Title and one button each.
      expect(find.text('Carla Ruiz'), findsOneWidget);
      expect(find.text('1 farm · 3 animals'), findsOneWidget);
      // A rancher without a full name shows the username.
      expect(find.text('dario'), findsOneWidget);
      expect(find.text('0 farms · 0 animals'), findsOneWidget);
      expect(find.text('2 ranchers found'), findsOneWidget);
    });

    testWidgets('renders in Spanish', (tester) async {
      final repos = _repos();
      when(repos.veterinary.availableRanchers).thenAnswer((_) async => [carla]);
      await open(tester, repos, locale: spanish);

      expect(find.text('Buscar por nombre o usuario'), findsOneWidget);
      expect(find.text('1 ganadero encontrado'), findsOneWidget);
      expect(find.text('1 finca · 3 animales'), findsOneWidget);
    });

    testWidgets('searches by name or username', (tester) async {
      final repos = _repos();
      when(repos.veterinary.availableRanchers)
          .thenAnswer((_) async => [carla, dario]);
      await open(tester, repos);

      await tester.enterText(find.byType(TextField), 'RUIZ');
      await tester.pumpAndSettle();
      expect(find.text('Carla Ruiz'), findsOneWidget);
      expect(find.text('dario'), findsNothing);
      expect(find.text('1 rancher found'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'dar');
      await tester.pumpAndSettle();
      expect(find.text('dario'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'nadie');
      await tester.pumpAndSettle();
      expect(find.text('No ranchers available to ask.'), findsOneWidget);
    });

    testWidgets(
      'asking sends the request and removes the rancher from the list',
      (tester) async {
        final repos = _repos();
        when(repos.veterinary.availableRanchers)
            .thenAnswer((_) async => [carla, dario]);
        when(() => repos.veterinary.addClient(11)).thenAnswer((_) async {});
        await open(tester, repos);

        await tester.tap(
          find.widgetWithText(FilledButton, 'Request access').first,
        );
        await tester.pumpAndSettle();

        verify(() => repos.veterinary.addClient(11)).called(1);
        expect(
          find.text('Request sent. You will see their data once they accept.'),
          findsOneWidget,
        );
        expect(find.text('Carla Ruiz'), findsNothing);
        expect(find.text('dario'), findsOneWidget);
      },
    );

    testWidgets('a rancher who already has a request answers a conflict', (
      tester,
    ) async {
      final repos = _repos();
      when(repos.veterinary.availableRanchers).thenAnswer((_) async => [carla]);
      when(() => repos.veterinary.addClient(11))
          .thenThrow(const AppException(ConflictError()));
      await open(tester, repos);

      await tester.tap(
        find.widgetWithText(FilledButton, 'Request access').first,
      );
      await tester.pumpAndSettle();

      expect(find.text('This item already exists.'), findsOneWidget);
      // The rancher stays, so the request can be tried again.
      expect(find.text('Carla Ruiz'), findsOneWidget);
    });

    testWidgets('without a connection the list shows the error and retries', (
      tester,
    ) async {
      final repos = _repos();
      when(repos.veterinary.availableRanchers)
          .thenThrow(const AppException(NetworkError()));
      await open(tester, repos);

      expect(find.textContaining('Could not reach the server'), findsOneWidget);

      when(repos.veterinary.availableRanchers).thenAnswer((_) async => [carla]);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Carla Ruiz'), findsOneWidget);
    });
  });
}
