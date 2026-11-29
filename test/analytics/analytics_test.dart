import 'package:anitec_flutter/sanitary/domain/health_event.dart';
import 'package:anitec_flutter/activities/domain/activity.dart';
import 'package:anitec_flutter/analytics/analytics_routes.dart';
import 'package:anitec_flutter/analytics/domain/analytics.dart';
import 'package:anitec_flutter/core/database/app_database.dart';
import 'package:anitec_flutter/financial/domain/financial_record.dart';
import 'package:anitec_flutter/livestock/domain/livestock.dart';
import 'package:anitec_flutter/livestock/domain/animal_status.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../financial/harness.dart';
import '../support/fakes.dart' as fx;

const myHerds = [
  Herd(id: 1, name: 'Los Pinos', ownerId: 7),
  Herd(id: 2, name: 'El Roble', ownerId: 7),
];

AnalyticsSnapshot compute({List<FinancialRecord> records = const []}) =>
    AnalyticsCalculator.compute(
      herds: myHerds,
      animals: fx.animals,
      events: fx.events,
      activities: fx.activities.take(3).toList(),
      records: records,
      clientCount: 2,
      today: fx.today,
    );

void main() {
  group('AnalyticsCalculator', () {
    test('counts only animals of the herds and their records', () {
      final s = compute();

      expect(s.herdCount, 2);
      // The foreign animal and its record count nowhere.
      expect(s.animalCount, 3);
      expect(s.healthyCount, 1);
      expect(s.observationCount, 1);
      expect(s.treatmentCount, 1);
      expect(s.attentionCount, 2);
      expect(s.recordCount, 2);
      expect(s.followUpCount, 1);
      expect(s.clientCount, 2);
    });

    test('groups records by kind, by herd and by month', () {
      final s = compute();

      expect(s.recordsByKind.first, (HealthTypes.incident, 1));
      expect(s.recordsByKind.firstWhere((e) => e.$1 == 'Vacuna').$2, 1);
      expect(s.recordsByKind.last, (RecordKinds.other, 0));
      expect([for (final h in s.recordsByHerd) h.recordCount], [1, 1]);
      expect(s.recordsByMonth, hasLength(analyticsMonths));
      expect(s.recordsByMonth.first.month, 5);
      expect(s.recordsByMonth.last.month, 10);
      expect(s.recordsByMonth.last.count, 2);
    });

    test('totals the finances in cents and counts activities by status', () {
      final s = compute(
        records: const [
          FinancialRecord(
            id: 1,
            ownerId: 7,
            type: 'Ingreso',
            category: 'x',
            amount: 0.1,
            date: '2026-10-01',
          ),
          FinancialRecord(
            id: 2,
            ownerId: 7,
            type: 'Ingreso',
            category: 'x',
            amount: 0.2,
            date: '2026-10-01',
          ),
          FinancialRecord(
            id: 3,
            ownerId: 7,
            type: 'Egreso',
            category: 'x',
            amount: 0.05,
            date: '2026-10-01',
          ),
        ],
      );

      expect(s.income, 0.3);
      expect(s.balance, 0.25);
      expect([for (final a in s.activitiesByStatus) a.$2], [1, 1, 1]);
    });

    test('an unknown record type counts as other', () {
      expect(RecordKinds.of('revision'), HealthTypes.checkup);
      expect(RecordKinds.of('Algo'), RecordKinds.other);
      expect(AnimalStatus.fromApi('Observacion').needsAttention, isTrue);
    });
  });

  group('screen', () {
    Future<void> seed(AppDatabase db) => db
        .into(db.financialRecords)
        .insert(
          FinancialRecordsCompanion.insert(
            id: const Value(1),
            ownerId: 7,
            type: const Value('Ingreso'),
            amount: const Value(500),
            date: const Value('2026-10-20'),
          ),
        );

    testWidgets('a rancher sees animals, charts and a text alternative', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpRoutes(
        tester,
        routes: analyticsRoutes,
        location: AnalyticsPaths.screen,
        adapter: fx.FakeAdapter({}),
        seed: seed,
        height: 4000,
      );

      expect(find.text('Registered animals'), findsOneWidget);
      expect(find.text('Herd status'), findsOneWidget);
      expect(find.text('Income and expenses'), findsOneWidget);
      expect(find.text('Assigned clients'), findsNothing);
      // The values of a chart are also written as a list.
      expect(find.text('Healthy'), findsOneWidget);
      expect(find.text('S/ 500.00'), findsWidgets);
      expect(
        find.bySemanticsLabel(
          RegExp(r'Herd status: Healthy 1, Under observation 1'),
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('a veterinarian sees clients and visits by farm', (
      tester,
    ) async {
      await pumpRoutes(
        tester,
        routes: analyticsRoutes,
        location: AnalyticsPaths.screen,
        adapter: fx.FakeAdapter({}),
        session: fx.veterinarianSession,
        height: 4000,
      );

      expect(find.text('Assigned clients'), findsOneWidget);
      expect(find.text('Health visits by farm'), findsOneWidget);
      expect(find.text('Activities by status'), findsOneWidget);
      expect(find.text('Income and expenses'), findsNothing);
    });
  });
}
