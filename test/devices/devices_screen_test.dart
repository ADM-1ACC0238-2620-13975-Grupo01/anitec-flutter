import 'package:anitec_flutter/core/database/app_database.dart';
import 'package:anitec_flutter/devices/devices_routes.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../financial/harness.dart';
import '../support/fakes.dart';

Map<String, dynamic> device({
  required int id,
  String name = 'Collar 01',
  String type = 'SmartCollar',
  String status = 'Online',
  int? herdId,
  int? animalId,
}) => {
  'id': id,
  'name': name,
  'type': type,
  'serialNumber': 'IOT-00$id',
  'status': status,
  'herdId': herdId,
  'animalId': animalId,
};

Map<String, dynamic> metric(int deviceId, String at, num value) => {
  'id': 1,
  'deviceId': deviceId,
  'type': 'Temperature',
  'value': value,
  'unit': '°C',
  'recordedAt': at,
};

FakeAdapter online() => FakeAdapter({
  'GET devices': (
    200,
    [
      device(id: 1, herdId: 1),
      device(
        id: 2,
        name: 'Scale 02',
        type: 'Scale',
        status: 'Maintenance',
        animalId: 1,
      ),
      // Attached to a farm that is not the rancher's.
      device(id: 3, name: 'Foreign', herdId: 3),
      // The web once stored translated labels.
      device(
        id: 4,
        name: 'Old label',
        type: 'Collar inteligente',
        status: 'Activo',
        herdId: 2,
      ),
    ],
  ),
  'GET device-metrics': (
    200,
    [
      metric(1, '2026-10-20T08:00:00', 38.5),
      metric(1, '2026-10-21T08:00:00', 39.1),
    ],
  ),
});

/// The farms and animals the user may see, in the database that scopes the devices.
Future<void> seedLivestock(AppDatabase db) async {
  for (final herd in herds.where((h) => h.ownerId == 7)) {
    await db
        .into(db.herds)
        .insert(
          HerdsCompanion.insert(
            id: Value(herd.id),
            name: herd.name,
            ownerId: herd.ownerId,
          ),
        );
  }
  await db
      .into(db.animals)
      .insert(
        AnimalsCompanion.insert(id: const Value(1), name: 'Luna', herdId: 1),
      );
}

/// Opens the list and then, if given, [then] over it, as a user would reach it.
Future<RoutesHarness> open(
  WidgetTester tester,
  FakeAdapter adapter, {
  String? then,
  bool veterinarian = false,
}) async {
  final app = await pumpRoutes(
    tester,
    routes: devicesRoutes,
    location: DevicesPaths.list,
    adapter: adapter,
    session: veterinarian ? veterinarianSession : rancherSession,
    seed: seedLivestock,
  );
  if (then != null) {
    app.router.push(then);
    await settle(tester);
  }
  return app;
}

Finder field(String label) => find.widgetWithText(TextField, label);

void main() {
  group('list', () {
    testWidgets('shows the devices of the user with their place and reading', (
      tester,
    ) async {
      await open(tester, online());

      expect(find.text('Collar 01'), findsOneWidget);
      expect(find.text('Scale 02'), findsOneWidget);
      expect(find.text('Foreign'), findsNothing);
      expect(find.textContaining('Farm: Los Pinos'), findsOneWidget);
      expect(find.textContaining('Animal: Luna'), findsOneWidget);
      // The latest of the two readings, and how many there are.
      expect(find.textContaining('Temperature: 39.1 °C'), findsOneWidget);
      expect(find.textContaining('2 registered'), findsOneWidget);
      expect(find.textContaining('No readings'), findsNWidgets(2));
      // API values are shown translated; old labels are understood too.
      expect(find.text('Smart collar'), findsNWidgets(2));
      expect(find.text('Scale'), findsOneWidget);
      expect(find.text('Maintenance'), findsOneWidget);
      expect(find.text('Online'), findsNWidgets(2));
      expect(find.text('SmartCollar'), findsNothing);
      expect(find.text('Activo'), findsNothing);
    });

    testWidgets('speaks Spanish', (tester) async {
      await pumpRoutes(
        tester,
        routes: devicesRoutes,
        location: DevicesPaths.list,
        adapter: online(),
        locale: const Locale('es'),
        seed: seedLivestock,
      );

      expect(find.text('Collar inteligente'), findsNWidgets(2));
      expect(find.text('En línea'), findsNWidgets(2));
      expect(find.textContaining('Finca: Los Pinos'), findsOneWidget);
    });

    testWidgets('a veterinarian reads devices but cannot change them', (
      tester,
    ) async {
      await open(tester, online(), veterinarian: true);

      expect(find.text('Collar 01'), findsOneWidget);
      expect(find.text('History'), findsWidgets);
      expect(find.text('Add device'), findsNothing);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('says so when there are no devices', (tester) async {
      await open(
        tester,
        FakeAdapter({
          'GET devices': (200, <Object>[]),
          'GET device-metrics': (200, <Object>[]),
        }),
      );

      expect(
        find.text('No devices linked to your farms or animals.'),
        findsOneWidget,
      );
    });

    testWidgets('offline it shows the last data and the connection message', (
      tester,
    ) async {
      await open(tester, online()..offline = true);

      expect(find.textContaining('Could not reach the server'), findsOneWidget);
      expect(find.text('Add device'), findsOneWidget);
    });
  });

  group('delete', () {
    testWidgets('asks first and removes the device', (tester) async {
      final adapter = online();
      adapter.responses['DELETE devices/1'] = (204, null);
      await open(tester, adapter);

      await tester.tap(find.text('Delete').first);
      await settle(tester);
      expect(
        find.text('Delete the device "Collar 01"? This cannot be undone.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await settle(tester);
      expect(adapter.requests.where((r) => r.method == 'DELETE'), isEmpty);

      await tester.tap(find.text('Delete').first);
      await settle(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Delete'),
        ),
      );
      await settle(tester);

      expect(
        adapter.requests.singleWhere((r) => r.method == 'DELETE').path,
        'devices/1',
      );
      expect(find.text('Collar 01'), findsNothing);
    });

    testWidgets('a refused delete keeps the device and says why', (
      tester,
    ) async {
      final adapter = online();
      adapter.responses['DELETE devices/1'] = (403, null);
      await open(tester, adapter);

      await tester.tap(find.text('Delete').first);
      await settle(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Delete'),
        ),
      );
      await settle(tester);

      expect(find.text('Collar 01'), findsOneWidget);
      expect(
        find.text('You do not have permission to do this.'),
        findsOneWidget,
      );
    });
  });

  group('create', () {
    testWidgets('does not send an incomplete device', (tester) async {
      final adapter = online();
      await open(tester, adapter, then: DevicesPaths.create);

      await tester.tap(find.text('Save'));
      await settle(tester);

      expect(find.text('This field is required'), findsNWidgets(2));
      expect(adapter.requests.where((r) => r.method == 'POST'), isEmpty);
    });

    testWidgets(
      'sends every field for a device of a farm and returns to the list',
      (tester) async {
        final adapter = online();
        adapter.responses['POST devices'] = (
          201,
          device(id: 9, name: 'New collar', herdId: 1),
        );
        await open(tester, adapter, then: DevicesPaths.create);

        await tester.enterText(field('Name'), '  New collar ');
        await tester.enterText(field('Serial number'), 'IOT-009');
        await tester.tap(find.text('Save'));
        await settle(tester);

        final post = adapter.requests.singleWhere((r) => r.method == 'POST');
        expect(post.body, {
          'name': 'New collar',
          'type': 'SmartCollar',
          'serialNumber': 'IOT-009',
          'status': 'Online',
          // The first farm is chosen for a new device.
          'herdId': 1,
          'animalId': null,
        });
        expect(find.text('Add IoT device'), findsNothing);
        expect(find.text('New collar'), findsOneWidget);
      },
    );

    testWidgets('an animal replaces the farm, never both', (tester) async {
      final adapter = online();
      adapter.responses['POST devices'] = (
        201,
        device(id: 9, name: 'Tag', type: 'RFIDTag', animalId: 1),
      );
      await open(tester, adapter, then: DevicesPaths.create);

      await tester.enterText(field('Name'), 'Tag');
      await tester.enterText(field('Serial number'), 'IOT-009');
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await settle(tester);
      await tester.tap(find.text('Identification ear tag').last);
      await settle(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Animal'));
      await settle(tester);
      // No animal is chosen yet.
      await tester.tap(find.text('Save'));
      await settle(tester);
      expect(find.text('This field is required'), findsOneWidget);
      expect(adapter.requests.where((r) => r.method == 'POST'), isEmpty);

      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await settle(tester);
      await tester.tap(find.text('Luna').last);
      await settle(tester);
      await tester.tap(find.text('Save'));
      await settle(tester);

      final post = adapter.requests.singleWhere((r) => r.method == 'POST');
      expect(post.body, containsPair('type', 'RFIDTag'));
      expect(post.body, containsPair('herdId', null));
      expect(post.body, containsPair('animalId', 1));
    });

    testWidgets('offline it stays open and shows the connection message', (
      tester,
    ) async {
      final adapter = online();
      await open(tester, adapter, then: DevicesPaths.create);
      adapter.offline = true;

      await tester.enterText(field('Name'), 'New collar');
      await tester.enterText(field('Serial number'), 'IOT-009');
      await tester.tap(find.text('Save'));
      await settle(tester);

      expect(find.text('Add IoT device'), findsOneWidget);
      expect(find.textContaining('Could not reach the server'), findsOneWidget);
    });
  });

  group('edit', () {
    testWidgets(
      'loads the device with its old labels normalized and saves it',
      (tester) async {
        final adapter = online();
        adapter.responses['PUT devices/4'] = (
          200,
          device(id: 4, name: 'Renamed', herdId: 2),
        );
        await open(tester, adapter, then: DevicesPaths.edit(4));

        expect(find.text('Edit IoT device'), findsOneWidget);
        expect(
          tester.widget<TextField>(field('Name')).controller!.text,
          'Old label',
        );
        expect(find.text('Smart collar'), findsOneWidget);
        expect(find.text('Online'), findsOneWidget);

        await tester.enterText(field('Name'), 'Renamed');
        await tester.tap(find.text('Save'));
        await settle(tester);

        final put = adapter.requests.singleWhere((r) => r.method == 'PUT');
        expect(put.path, 'devices/4');
        expect(put.body, {
          'name': 'Renamed',
          'type': 'SmartCollar',
          'serialNumber': 'IOT-004',
          'status': 'Online',
          'herdId': 2,
          'animalId': null,
        });
        expect(find.text('Edit IoT device'), findsNothing);
        expect(find.text('Renamed'), findsOneWidget);
      },
    );
  });

  group('history', () {
    testWidgets('shows the latest reading and every reading, newest first', (
      tester,
    ) async {
      final adapter = online();
      adapter.responses['GET devices/1/metrics'] = (
        200,
        [
          metric(1, '2026-10-20T08:00:00', 38.5),
          metric(1, '2026-10-22T09:30:15', 40),
          metric(1, '2026-10-21T08:00:00', 39.1),
        ],
      );
      adapter.responses['GET devices/1/latest-metric'] = (
        200,
        metric(1, '2026-10-22T09:30:15', 40),
      );
      await open(tester, adapter, then: DevicesPaths.history(1));

      expect(find.text('Collar 01'), findsOneWidget);
      expect(find.text('Last reading'), findsOneWidget);
      expect(find.text('Temperature · 2026-10-22 09:30'), findsOneWidget);
      double top(String text) => tester.getTopLeft(find.text(text).last).dy;
      expect(top('40 °C'), lessThan(top('39.1 °C')));
      expect(top('39.1 °C'), lessThan(top('38.5 °C')));
    });

    testWidgets('a device without readings says so', (tester) async {
      final adapter = online();
      adapter.responses['GET devices/2/metrics'] = (200, <Object>[]);
      adapter.responses['GET devices/2/latest-metric'] = (404, null);
      await open(tester, adapter, then: DevicesPaths.history(2));

      expect(find.text('No readings'), findsOneWidget);
      expect(
        find.text('This device has not reported any readings yet.'),
        findsOneWidget,
      );
    });

    testWidgets('offline it says so instead of showing nothing', (
      tester,
    ) async {
      final adapter = online();
      final app = await open(tester, adapter);
      adapter.offline = true;

      app.router.push(DevicesPaths.history(1));
      await settle(tester);

      expect(find.textContaining('Could not reach the server'), findsOneWidget);
      expect(
        find.text('This device has not reported any readings yet.'),
        findsOneWidget,
      );
    });
  });

  test('More offers devices to both roles', () {
    expect(devicesMoreEntries.single.id, 'devices');
    expect(devicesMoreEntries.single.roles, hasLength(2));
  });
}
