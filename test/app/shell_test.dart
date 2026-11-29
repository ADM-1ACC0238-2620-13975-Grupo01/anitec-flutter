import 'package:anitec_flutter/app/more/more_entries.dart';
import 'package:anitec_flutter/app/more/more_entry.dart';
import 'package:anitec_flutter/core/database/app_database.dart';
import 'package:anitec_flutter/core/session/user_session.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';

void main() {
  late MockAuthRepository auth;

  setUp(() => auth = MockAuthRepository());

  Future<AppDatabase> open(WidgetTester tester, UserSession session) async {
    final container = await pumpApp(
      tester,
      repos: stubRepositories(),
      auth: auth,
      store: InMemorySessionStore(session),
    );
    return container.read(appDatabaseProvider);
  }

  Iterable<String> tabLabels(WidgetTester tester) => tester
      .widgetList<NavigationDestination>(find.byType(NavigationDestination))
      .map((d) => d.label);

  group('tabs', () {
    testWidgets('a rancher has Home, Animals, Health, Activities and More', (
      tester,
    ) async {
      await open(tester, rancherSession);

      expect(tabLabels(tester), [
        'Home',
        'Animals',
        'Health',
        'Activities',
        'More',
      ]);
    });

    testWidgets('a veterinarian has Patients where the rancher has Animals', (
      tester,
    ) async {
      await open(tester, veterinarianSession);

      expect(tabLabels(tester), [
        'Home',
        'Patients',
        'Health',
        'Activities',
        'More',
      ]);
    });

    testWidgets('the app bar names the tab and each tab opens its screen', (
      tester,
    ) async {
      await open(tester, rancherSession);
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Home')),
        findsOneWidget,
      );

      await openTab(tester, 'Animals');
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Animals'),
        ),
        findsOneWidget,
      );
      expect(find.text('Hello, Ana Pérez'), findsNothing);

      await openTab(tester, 'Home');
      expect(find.text('Hello, Ana Pérez'), findsOneWidget);
    });

    testWidgets('a veterinarian does not get the rancher dashboard', (
      tester,
    ) async {
      await open(tester, veterinarianSession);

      // The veterinarian gets their own dashboard, not the rancher's.
      expect(find.text('Hello, Vera Vet'), findsOneWidget);
      expect(
        find.text('An overview of your clients and their animals.'),
        findsOneWidget,
      );
    });

    testWidgets('the scanner opens from the app bar and goes back', (
      tester,
    ) async {
      await open(tester, rancherSession);

      await tester.tap(find.byTooltip('Scan an animal tag'));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('a wide screen uses a rail instead of the bottom bar', (
      tester,
    ) async {
      await open(tester, rancherSession);
      expect(find.byType(NavigationBar), findsOneWidget);

      tester.view.physicalSize = const Size(1000, 800);
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });
  });

  group('the More tab', () {
    testWidgets('shows who is signed in', (tester) async {
      await open(tester, rancherSession);

      await openTab(tester, 'More');

      expect(find.text('Ana Pérez'), findsOneWidget);
      expect(find.text('ana'), findsOneWidget);
      expect(find.text('RANCHER'), findsOneWidget);
    });

    testWidgets('lists the rows of the modules for the role, in order', (
      tester,
    ) async {
      final added = [
        MoreEntry.link(
          id: 'test-second',
          order: 20,
          icon: Icons.attach_money,
          title: (_) => 'Second row',
          location: '/terms',
        ),
        MoreEntry.link(
          id: 'test-first',
          order: 10,
          icon: Icons.business,
          title: (_) => 'First row',
          location: '/terms',
        ),
        MoreEntry.link(
          id: 'test-vet-only',
          order: 5,
          icon: Icons.groups,
          title: (_) => 'Vet only row',
          location: '/terms',
          roles: const {UserRole.veterinarian},
          badge: (_) => 3,
        ),
      ];
      allMoreEntries.addAll(added);
      addTearDown(() => allMoreEntries.removeWhere(added.contains));

      await open(tester, rancherSession);
      await openTab(tester, 'More');

      final first = tester.getTopLeft(find.text('First row')).dy;
      final second = tester.getTopLeft(find.text('Second row')).dy;
      expect(first, lessThan(second));
      expect(find.text('Vet only row'), findsNothing);
    });

    testWidgets('a veterinarian sees the rows meant for them, with a badge', (
      tester,
    ) async {
      final entry = MoreEntry.link(
        id: 'test-vet',
        order: 1,
        icon: Icons.groups,
        title: (_) => 'Clients row',
        location: '/terms',
        roles: const {UserRole.veterinarian},
        badge: (_) => 3,
      );
      allMoreEntries.add(entry);
      addTearDown(() => allMoreEntries.remove(entry));

      await open(tester, veterinarianSession);
      await openTab(tester, 'More');

      expect(find.text('Clients row'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });
  });

  group('sync banner', () {
    Future<void> addOperation(AppDatabase db, {bool failed = false}) => db
        .into(db.pendingOperations)
        .insert(
          PendingOperationsCompanion.insert(
            kind: 'create_animal',
            localId: -1,
            payload: '{}',
            createdAt: 1,
            failed: Value(failed),
          ),
        );

    testWidgets('is hidden when everything is synced', (tester) async {
      await open(tester, rancherSession);

      expect(find.textContaining('waiting to sync'), findsNothing);
      expect(find.textContaining('could not be synced'), findsNothing);
    });

    testWidgets('counts the changes waiting to be sent', (tester) async {
      final db = await open(tester, rancherSession);

      await addOperation(db);
      await tester.pumpAndSettle();

      expect(find.text('1 change waiting to sync'), findsOneWidget);
    });

    testWidgets('offers Retry and Discard for the refused changes', (
      tester,
    ) async {
      final db = await open(tester, rancherSession);

      await addOperation(db, failed: true);
      await addOperation(db, failed: true);
      await tester.pumpAndSettle();

      expect(find.text('2 changes could not be synced'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Discard'), findsOneWidget);
    });

    testWidgets('signing out with unsynced changes asks first', (tester) async {
      final db = await open(tester, rancherSession);
      await addOperation(db);
      await tester.pumpAndSettle();
      await openTab(tester, 'More');

      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(find.text('Sign out?'), findsOneWidget);
      expect(find.textContaining('1 change is not synced yet'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsNothing);

      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    });
  });
}
