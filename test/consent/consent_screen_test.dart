import 'package:anitec_flutter/consent/consent_providers.dart';
import 'package:anitec_flutter/consent/consent_routes.dart';
import 'package:anitec_flutter/consent/data/consent_repository_impl.dart';
import 'package:anitec_flutter/core/session/session_controller.dart';
import 'package:anitec_flutter/core/session/user_session.dart';
import 'package:anitec_flutter/veterinary/domain/vet_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/db.dart';
import '../support/fakes.dart';
import '../veterinary/fake_backend.dart';
import '../veterinary/pump_helpers.dart';

void main() {
  late FakeBackend backend;
  late StubRepos repos;

  setUp(() {
    backend = FakeBackend()..anaLink = ClientStatuses.pending;
    repos = stubRepositories();
  });

  Future<void> open(WidgetTester tester, {Locale? locale}) => pumpRouted(
    tester,
    repos: repos,
    session: rancherSession,
    initialLocation: consentPath,
    routes: consentRoutes,
    locale: locale ?? const Locale('en'),
    overrides: [
      consentRepositoryProvider.overrideWithValue(
        ConsentRepositoryImpl(fakeDio(backend.adapter), () => rancherSession),
      ),
    ],
  );

  testWidgets('shows a request with accept and reject, never the API text', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Veterinarians'), findsOneWidget);
    expect(find.text('Veterinarian access'), findsOneWidget);
    expect(find.text('Requests'), findsOneWidget);
    expect(find.text('Vera Vet'), findsOneWidget);
    expect(find.text('@vet'), findsOneWidget);
    expect(find.text('Requested on 2026-10-20'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Accept'), findsOneWidget);
    expect(find.text('Reject'), findsOneWidget);
    expect(find.text('Revoke access'), findsNothing);
  });

  testWidgets('renders in Spanish', (tester) async {
    await open(tester, locale: spanish);

    expect(find.text('Acceso de veterinarios'), findsOneWidget);
    expect(find.text('Solicitudes'), findsOneWidget);
    expect(find.text('Solicitado el 2026-10-20'), findsOneWidget);
    expect(find.text('Pendiente'), findsOneWidget);
    expect(find.text('Aceptar'), findsOneWidget);
    expect(find.text('Rechazar'), findsOneWidget);
  });

  testWidgets('accepting moves the veterinarian to "With access"', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();

    expect(backend.anaLink, ClientStatuses.accepted);
    expect(find.text('Request accepted'), findsOneWidget);
    expect(find.text('With access'), findsOneWidget);
    expect(find.text('Has access'), findsOneWidget);
    expect(find.text('Revoke access'), findsOneWidget);
    expect(find.text('Accept'), findsNothing);
    // What the veterinarian may see changed: their cache is brought up to date.
    verify(repos.veterinary.refresh).called(greaterThanOrEqualTo(1));
  });

  testWidgets('rejecting closes the request', (tester) async {
    await open(tester);

    await tester.tap(find.text('Reject'));
    await tester.pumpAndSettle();

    expect(backend.anaLink, ClientStatuses.rejected);
    expect(find.text('Request rejected'), findsOneWidget);
    expect(find.text('Closed'), findsOneWidget); // The section title.
    expect(find.text('Rejected'), findsOneWidget);
    expect(find.text('Accept'), findsNothing);
  });

  testWidgets('revoking asks first, then closes the access', (tester) async {
    backend.anaLink = ClientStatuses.accepted;
    await open(tester);

    await tester.tap(find.text('Revoke access'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Revoke the access of Vera Vet?'),
      findsOneWidget,
    );

    // Cancelling changes nothing.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(backend.anaLink, ClientStatuses.accepted);

    await tester.tap(find.text('Revoke access'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(TextButton, 'Revoke access'),
      ),
    );
    await tester.pumpAndSettle();

    expect(backend.anaLink, ClientStatuses.revoked);
    expect(find.text('Access revoked'), findsOneWidget);
    expect(find.text('Revoked'), findsOneWidget);
    expect(find.text('Revoke access'), findsNothing);
  });

  testWidgets(
    'a request that was answered elsewhere shows the conflict and the real state',
    (tester) async {
      await open(tester);
      // Another device accepted it first: the server refuses a second answer.
      backend.anaLink = ClientStatuses.accepted;
      backend.intercept = (options) =>
          options.path.endsWith('/accept') ? (409, null) : null;

      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();

      expect(find.text('This item already exists.'), findsOneWidget);
      // The list was read again: it shows what the server holds.
      expect(find.text('Has access'), findsOneWidget);
    },
  );

  testWidgets(
    'without a connection the first load shows the error and retries',
    (tester) async {
      backend.adapter.offline = true;
      await open(tester);

      expect(find.textContaining('Could not reach the server'), findsOneWidget);
      expect(find.text('Accept'), findsNothing);

      backend.adapter.offline = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Vera Vet'), findsOneWidget);
    },
  );

  testWidgets('an action without a connection fails and keeps the list', (
    tester,
  ) async {
    await open(tester);
    backend.adapter.offline = true;

    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not reach the server'), findsOneWidget);
    // The reload failed too: the list that was shown stays, with its buttons ready for another try.
    expect(find.text('Vera Vet'), findsOneWidget);
    expect(find.text('Accept'), findsOneWidget);
    expect(backend.anaLink, ClientStatuses.pending);
  });

  testWidgets('says so when nobody asked for access', (tester) async {
    backend.anaLink = null;
    await open(tester);

    expect(
      find.text('No veterinarian has asked for access yet.'),
      findsOneWidget,
    );
  });

  group('badge of the More tab', () {
    ProviderContainer containerFor(
      FakeBackend backend, {
      bool veterinarian = false,
    }) {
      final container = ProviderContainer(
        overrides: [
          consentRepositoryProvider.overrideWithValue(
            ConsentRepositoryImpl(
              fakeDio(backend.adapter),
              () => rancherSession,
            ),
          ),
          sessionControllerProvider.overrideWith(
            () => SignedInSessionController(
              veterinarian ? veterinarianSession : rancherSession,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('counts the requests waiting for an answer', () async {
      final container = containerFor(backend);

      expect(await container.read(pendingRequestsCountProvider.future), 1);

      backend.anaLink = ClientStatuses.accepted;
      container.invalidate(pendingRequestsCountProvider);
      expect(await container.read(pendingRequestsCountProvider.future), 0);
    });

    test('is zero for a veterinarian and does not ask the server', () async {
      final container = containerFor(backend, veterinarian: true);

      expect(await container.read(pendingRequestsCountProvider.future), 0);
      expect(backend.adapter.requests, isEmpty);
    });

    test('has a row for ranchers only', () {
      final entry = consentMoreEntries.single;

      expect(entry.id, 'consent');
      expect(entry.roles, {UserRole.rancher});
    });
  });
}
