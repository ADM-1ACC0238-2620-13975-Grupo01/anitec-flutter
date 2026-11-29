import 'package:anitec_flutter/core/outbox/outbox.dart';
import 'package:anitec_flutter/financial/financial_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import 'harness.dart';

Map<String, dynamic> record({
  required int id,
  int ownerId = 7,
  String type = 'Ingreso',
  String category = 'Venta de leche',
  num amount = 100,
  String date = '2026-10-20',
  String description = '',
  int version = 1,
}) => {
  'id': id,
  'ownerId': ownerId,
  'type': type,
  'category': category,
  'amount': amount,
  'date': date,
  'description': description,
  'version': version,
};

final apiRecords = [
  record(id: 1, amount: 1250.5, description: 'October milk', version: 3),
  record(
    id: 2,
    type: 'Egreso',
    category: 'Alimento',
    amount: 300.25,
    date: '2026-10-10',
  ),
  record(id: 3, ownerId: 99, amount: 9999, description: 'Somebody else'),
];

FakeAdapter online() =>
    FakeAdapter({'GET financial-records': (200, apiRecords)});

Future<RoutesHarness> openList(WidgetTester tester, FakeAdapter adapter) =>
    pumpRoutes(
      tester,
      routes: financialRoutes,
      location: FinancialPaths.list,
      adapter: adapter,
    );

Finder field(String label) => find.widgetWithText(TextField, label);

void main() {
  group('list', () {
    testWidgets('shows the totals and the records of the rancher only', (
      tester,
    ) async {
      await openList(tester, online());

      // Income 1250.50, expenses 300.25, balance 950.25; the foreign record counts nowhere.
      expect(find.textContaining('S/ 1,250.50'), findsNWidgets(2));
      expect(find.textContaining('S/ 300.25'), findsNWidgets(2));
      expect(find.text('S/ 950.25'), findsOneWidget);
      expect(find.textContaining('Somebody else'), findsNothing);
      expect(find.textContaining('S/ 9,999.00'), findsNothing);
      // The API values are shown translated, never raw.
      expect(find.text('Milk sales'), findsOneWidget);
      expect(find.text('Feed'), findsWidgets);
      expect(find.text('Income'), findsWidgets);
      expect(find.text('Expense'), findsWidgets);
      expect(find.text('Ingreso'), findsNothing);
      expect(find.text('Egreso'), findsNothing);
      expect(find.text('Venta de leche'), findsNothing);
    });

    testWidgets('speaks Spanish with its own separators', (tester) async {
      await pumpRoutes(
        tester,
        routes: financialRoutes,
        location: FinancialPaths.list,
        adapter: online(),
        locale: const Locale('es'),
      );

      expect(find.text('Gestión financiera'), findsOneWidget);
      expect(find.text('S/ 950,25'), findsOneWidget);
      expect(find.text('Ingreso'), findsWidgets);
      expect(find.text('Egreso'), findsWidgets);
    });

    testWidgets('a type filter narrows the list and its totals', (
      tester,
    ) async {
      await openList(tester, online());

      await tester.tap(find.widgetWithText(ChoiceChip, 'Expense'));
      await settle(tester);

      expect(find.textContaining('October milk'), findsNothing);
      // Income is zero and the balance is the negative expenses.
      expect(find.text('S/ 0.00'), findsOneWidget);
      expect(find.text('S/ -300.25'), findsOneWidget);
      expect(find.text('Totals of the filtered transactions'), findsOneWidget);

      await tester.tap(find.text('Clear filters'));
      await settle(tester);
      expect(find.textContaining('October milk'), findsOneWidget);
    });

    testWidgets('a category filter and an empty result', (tester) async {
      await openList(tester, online());

      await tester.tap(find.byType(DropdownButtonFormField<String?>));
      await settle(tester);
      await tester.tap(find.text('Transport').last);
      await settle(tester);

      expect(find.text('No transactions match the filters.'), findsOneWidget);
      expect(find.text('Milk sales'), findsNothing);
    });

    testWidgets('an empty cache says there is nothing yet', (tester) async {
      await openList(
        tester,
        FakeAdapter({'GET financial-records': (200, <Object>[])}),
      );

      expect(
        find.text('No financial transactions registered.'),
        findsOneWidget,
      );
      expect(find.text('S/ 0.00'), findsNWidgets(3));
    });

    testWidgets('without a connection it keeps working and says so', (
      tester,
    ) async {
      final adapter = online()..offline = true;

      await openList(tester, adapter);

      expect(find.textContaining('Could not reach the server'), findsOneWidget);
      expect(find.text('New transaction'), findsOneWidget);
    });

    testWidgets('detail shows every field', (tester) async {
      await openList(tester, online());

      await tester.tap(find.text('Details').first);
      await settle(tester);

      expect(find.text('Transaction detail'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.textContaining('October milk'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('2026-10-20'),
        ),
        findsOneWidget,
      );
    });
  });

  group('create', () {
    testWidgets('does not send an invalid amount', (tester) async {
      final adapter = online();
      await openList(tester, adapter);
      adapter.requests.clear();
      await tester.tap(find.text('New transaction'));
      await settle(tester);

      await tester.enterText(field('Amount'), '1.234');
      await tester.tap(find.text('Save'));
      await settle(tester);

      expect(
        find.text('Enter an amount greater than 0 with up to two decimals.'),
        findsOneWidget,
      );
      expect(adapter.requests.where((r) => r.method == 'POST'), isEmpty);
    });

    testWidgets(
      'sends the record with all its fields and returns to the list',
      (tester) async {
        final adapter = online();
        adapter.responses['POST financial-records'] = (
          201,
          record(
            id: 10,
            type: 'Egreso',
            category: 'Transporte',
            amount: 45.5,
            date: '2026-10-23',
            description: 'Truck',
          ),
        );
        await openList(tester, adapter);
        await tester.tap(find.text('New transaction'));
        await settle(tester);

        await tester.tap(find.byType(DropdownButtonFormField<String>).first);
        await settle(tester);
        await tester.tap(find.text('Expense').last);
        await settle(tester);
        await tester.tap(find.byType(DropdownButtonFormField<String>).last);
        await settle(tester);
        await tester.tap(find.text('Transport').last);
        await settle(tester);
        // A decimal comma is accepted.
        await tester.enterText(field('Amount'), '45,5');
        await tester.enterText(field('Description'), ' Truck ');
        await tester.tap(find.text('Save'));
        await settle(tester);

        final post = adapter.requests.singleWhere((r) => r.method == 'POST');
        expect(post.headers['Idempotency-Key'], isNotEmpty);
        expect(post.body, {
          'ownerId': 7,
          'type': 'Egreso',
          'category': 'Transporte',
          'amount': 45.5,
          'date': '2026-10-23',
          'description': 'Truck',
        });
        // Back on the list, which now shows the new record.
        expect(find.text('Register transaction'), findsNothing);
        expect(find.textContaining('Truck'), findsOneWidget);
        expect(find.textContaining('S/ 45.50'), findsWidgets);
      },
    );

    testWidgets('offline, the record is queued and shown as pending sync', (
      tester,
    ) async {
      final adapter = online();
      final app = await openList(tester, adapter);
      adapter.offline = true;
      await tester.tap(find.text('New transaction'));
      await settle(tester);

      await tester.enterText(field('Amount'), '80');
      await tester.enterText(field('Description'), 'Offline sale');
      await tester.tap(find.text('Save'));
      // The message disappears after a few seconds, so look for it while the save runs.
      final saved = find.text(
        'No connection: the transaction is saved on this device and will be sent later.',
      );
      for (var i = 0; i < 20 && saved.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(
        find.text(
          'No connection: the transaction is saved on this device and will be sent later.',
        ),
        findsOneWidget,
      );
      await settle(tester);
      expect(find.text('Pending sync'), findsOneWidget);
      expect(find.textContaining('Offline sale'), findsOneWidget);
      // A record that only exists on the device can be neither edited nor deleted.
      // (the two synced records keep theirs).
      expect(find.text('Edit'), findsNWidgets(2));
      expect(find.text('Delete'), findsNWidgets(2));
      final queued = await app.db.select(app.db.pendingOperations).get();
      expect(queued.single.kind, OutboxKinds.createFinancialRecord);
      expect(queued.single.payload, contains('"amount":80.0'));
    });
  });

  group('edit', () {
    testWidgets('loads the record, saves against its version and shows it', (
      tester,
    ) async {
      final adapter = online();
      adapter.responses['PUT financial-records/1'] = (
        200,
        record(id: 1, amount: 1300, description: 'October milk', version: 4),
      );
      await openList(tester, adapter);

      await tester.tap(find.text('Edit').first);
      await settle(tester);
      expect(find.text('Edit transaction'), findsOneWidget);
      expect(
        tester.widget<TextField>(field('Amount')).controller!.text,
        '1250.5',
      );
      expect(
        tester.widget<TextField>(field('Description')).controller!.text,
        'October milk',
      );

      await tester.enterText(field('Amount'), '1300');
      await tester.tap(find.text('Save'));
      await settle(tester);

      final put = adapter.requests.singleWhere((r) => r.method == 'PUT');
      expect(put.headers['If-Match'], '"3"');
      expect((put.body as Map)['amount'], 1300.0);
      expect(find.text('Edit transaction'), findsNothing);
      expect(find.textContaining('S/ 1,300.00'), findsWidgets);
    });

    testWidgets(
      'a conflict shows the differences and keep mine resends on the new version',
      (tester) async {
        final adapter = online();
        var puts = 0;
        adapter.handler = (options) {
          if (options.method != 'PUT') return null;
          puts++;
          return puts == 1
              ? (
                  412,
                  {
                    'currentVersion': 4,
                    'current': record(
                      id: 1,
                      amount: 1400,
                      description: 'October milk',
                      version: 4,
                    ),
                  },
                )
              : (
                  200,
                  record(
                    id: 1,
                    amount: 1300,
                    description: 'October milk',
                    version: 5,
                  ),
                );
        };
        await openList(tester, adapter);
        await tester.tap(find.text('Edit').first);
        await settle(tester);

        await tester.enterText(field('Amount'), '1300');
        await tester.tap(find.text('Save'));
        await settle(tester);

        expect(find.text('This item changed somewhere else'), findsOneWidget);
        expect(find.text('Amount'), findsWidgets);
        expect(find.text('Yours: 1300.0'), findsOneWidget);
        expect(find.text('Server: 1400.0'), findsOneWidget);

        await tester.tap(find.text('Keep mine'));
        await settle(tester);

        final puts2 = adapter.requests.where((r) => r.method == 'PUT').toList();
        expect(puts2.map((r) => r.headers['If-Match']), ['"3"', '"4"']);
        expect(find.text('Edit transaction'), findsNothing);
        expect(find.textContaining('S/ 1,300.00'), findsWidgets);
      },
    );

    testWidgets('a conflict resolved with the server version closes the form', (
      tester,
    ) async {
      final adapter = online();
      adapter.responses['PUT financial-records/1'] = (
        412,
        {
          'currentVersion': 4,
          'current': record(
            id: 1,
            amount: 1400,
            description: 'October milk',
            version: 4,
          ),
        },
      );
      await openList(tester, adapter);
      await tester.tap(find.text('Edit').first);
      await settle(tester);
      await tester.enterText(field('Amount'), '1300');
      await tester.tap(find.text('Save'));
      await settle(tester);

      await tester.tap(find.text("Use the server's version"));
      await settle(tester);

      expect(find.text('Edit transaction'), findsNothing);
      expect(adapter.requests.where((r) => r.method == 'PUT'), hasLength(1));
      // The cache already holds the server copy.
      expect(find.textContaining('S/ 1,400.00'), findsWidgets);
    });

    testWidgets('cancelling the conflict keeps the form and the edit', (
      tester,
    ) async {
      final adapter = online();
      adapter.responses['PUT financial-records/1'] = (
        412,
        {
          'currentVersion': 4,
          'current': record(
            id: 1,
            amount: 1400,
            description: 'October milk',
            version: 4,
          ),
        },
      );
      await openList(tester, adapter);
      await tester.tap(find.text('Edit').first);
      await settle(tester);
      await tester.enterText(field('Amount'), '1300');
      await tester.tap(find.text('Save'));
      await settle(tester);

      await tester.tap(find.text('Cancel').last);
      await settle(tester);

      expect(find.text('Edit transaction'), findsOneWidget);
      expect(
        tester.widget<TextField>(field('Amount')).controller!.text,
        '1300',
      );
    });

    testWidgets('offline the edit is refused with the connection message', (
      tester,
    ) async {
      final adapter = online();
      await openList(tester, adapter);
      await tester.tap(find.text('Edit').first);
      await settle(tester);
      adapter.offline = true;

      await tester.tap(find.text('Save'));
      await settle(tester);

      expect(find.text('Edit transaction'), findsOneWidget);
      expect(find.textContaining('Could not reach the server'), findsOneWidget);
      expect(await Future.value(adapter.requests.last.method), 'PUT');
    });
  });

  group('delete', () {
    testWidgets('asks first, then deletes against the version', (tester) async {
      final adapter = online();
      adapter.responses['DELETE financial-records/2'] = (204, null);
      await openList(tester, adapter);

      await tester.tap(find.text('Delete').last);
      await settle(tester);
      expect(
        find.text('Do you want to delete this transaction?'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await settle(tester);
      expect(adapter.requests.where((r) => r.method == 'DELETE'), isEmpty);

      await tester.tap(find.text('Delete').last);
      await settle(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Delete'),
        ),
      );
      await settle(tester);

      final delete = adapter.requests.singleWhere((r) => r.method == 'DELETE');
      expect(delete.path, 'financial-records/2');
      expect(delete.headers['If-Match'], '"1"');
      expect(find.text('Feed'), findsNothing);
      expect(find.textContaining('S/ 300.25'), findsNothing);
    });

    testWidgets('a record changed elsewhere is refused and refreshed', (
      tester,
    ) async {
      final adapter = online();
      adapter.responses['DELETE financial-records/2'] = (
        412,
        {
          'currentVersion': 2,
          'current': record(
            id: 2,
            type: 'Egreso',
            category: 'Alimento',
            amount: 310,
            date: '2026-10-10',
            version: 2,
          ),
        },
      );
      await openList(tester, adapter);

      await tester.tap(find.text('Delete').last);
      await settle(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Delete'),
        ),
      );
      await settle(tester);

      expect(
        find.text(
          'This item was changed somewhere else. Review the new version before saving.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('S/ 310.00'), findsWidgets);
    });
  });

  testWidgets('the More tab offers Finance to a rancher only', (tester) async {
    final entry = financialMoreEntries.single;

    expect(entry.id, 'finance');
    expect(entry.roles, {rancherSession.role});
    expect(
      financialMoreEntries.map(
        (e) => e.roles.contains(veterinarianSession.role),
      ),
      [false],
    );
  });
}
