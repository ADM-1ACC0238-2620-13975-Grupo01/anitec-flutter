// Feature context: indicators and chart data computed from the local cache.

import '../../activities/domain/activity.dart';
import '../../core/util/iso_date.dart';
import '../../financial/domain/financial_record.dart';
import '../../livestock/domain/animal_status.dart';
import '../../livestock/domain/livestock.dart';
import '../../sanitary/domain/health_event.dart';

/// Health record kinds of the "records by type" chart; every other text counts as [other].
abstract final class RecordKinds {
  static const other = 'Otros';
  static const all = [
    HealthTypes.incident,
    HealthTypes.vaccine,
    HealthTypes.checkup,
    HealthTypes.treatment,
    HealthTypes.diagnosis,
    other,
  ];

  /// The kind a record type belongs to, ignoring case.
  static String of(String type) =>
      all
          .where(
            (kind) => kind != other && kind.toLowerCase() == type.toLowerCase(),
          )
          .firstOrNull ??
      other;
}

/// Health records of one farm.
class HerdActivity {
  const HerdActivity({
    required this.herdId,
    required this.herdName,
    required this.recordCount,
  });

  final int herdId;
  final String herdName;
  final int recordCount;
}

/// Health records of one month (`yyyy-MM`).
class MonthCount {
  const MonthCount(this.year, this.month, this.count);

  final int year;
  final int month;
  final int count;
}

/// Number of months the "records over time" chart covers, the current one included.
const analyticsMonths = 6;

/// Everything the analytics screen shows, computed from the cache of the signed-in user.
class AnalyticsSnapshot {
  const AnalyticsSnapshot({
    this.herdCount = 0,
    this.animalCount = 0,
    this.healthyCount = 0,
    this.observationCount = 0,
    this.treatmentCount = 0,
    this.otherStatusCount = 0,
    this.attentionCount = 0,
    this.recordCount = 0,
    this.followUpCount = 0,
    this.clientCount = 0,
    this.income = 0,
    this.expenses = 0,
    this.recordsByKind = const [],
    this.recordsByHerd = const [],
    this.recordsByMonth = const [],
    this.animalsBySpecies = const [],
    this.activitiesByStatus = const [],
  });

  final int herdCount;
  final int animalCount;
  final int healthyCount;
  final int observationCount;
  final int treatmentCount;

  /// Animals whose status is none of the three above (sold, for instance).
  final int otherStatusCount;

  /// Animals in observation or in treatment.
  final int attentionCount;
  final int recordCount;

  /// Records with a next due date.
  final int followUpCount;

  /// Clients who gave access to a veterinarian.
  final int clientCount;

  /// Totals of the rancher's records; a veterinarian has none.
  final double income;
  final double expenses;

  /// Records per kind, in the order of [RecordKinds.all].
  final List<(String, int)> recordsByKind;
  final List<HerdActivity> recordsByHerd;

  /// The last [analyticsMonths] months, oldest first.
  final List<MonthCount> recordsByMonth;

  /// Animals per species, the most numerous first.
  final List<(String, int)> animalsBySpecies;

  /// Activities per status, in the order of [ActivityStatuses.all] (cancelled ones are not counted).
  final List<(String, int)> activitiesByStatus;

  /// Income minus expenses, to the cent.
  double get balance =>
      FinancialSummary(income: income, expenses: expenses).balance;

  bool get hasAnimals => animalCount > 0;
  bool get hasRecords => recordCount > 0;
}

/// Computes the indicators. The server also has dashboard endpoints, but they are not scoped to the
/// user, so everything comes from the cache, which already holds only what the user may see.
abstract final class AnalyticsCalculator {
  static AnalyticsSnapshot compute({
    required List<Herd> herds,
    required List<Animal> animals,
    required List<HealthEvent> events,
    required List<Activity> activities,
    required List<FinancialRecord> records,
    required int clientCount,
    required DateTime today,
  }) {
    final herdIds = {for (final herd in herds) herd.id};
    // Archived animals are kept on the server but do not count in the herd, as on the dashboard.
    final scoped = animals
        .where((a) => herdIds.contains(a.herdId) && !a.isArchived)
        .toList();
    final animalHerd = {for (final animal in scoped) animal.id: animal.herdId};
    final scopedEvents = events
        .where((e) => animalHerd.containsKey(e.animalId))
        .toList();

    int statusCount(AnimalStatus status) =>
        scoped.where((a) => a.healthStatus == status).length;
    final healthy = statusCount(AnimalStatus.healthy);
    final observation = statusCount(AnimalStatus.observation);
    final treatment = statusCount(AnimalStatus.inTreatment);

    final byKind = <String, int>{};
    final byHerd = <int, int>{};
    for (final event in scopedEvents) {
      byKind.update(
        RecordKinds.of(event.type),
        (n) => n + 1,
        ifAbsent: () => 1,
      );
      byHerd.update(
        animalHerd[event.animalId]!,
        (n) => n + 1,
        ifAbsent: () => 1,
      );
    }

    final summary = FinancialScope.summarize(records);
    return AnalyticsSnapshot(
      herdCount: herds.length,
      animalCount: scoped.length,
      healthyCount: healthy,
      observationCount: observation,
      treatmentCount: treatment,
      otherStatusCount: scoped.length - healthy - observation - treatment,
      attentionCount: scoped.where((a) => a.healthStatus.needsAttention).length,
      recordCount: scopedEvents.length,
      followUpCount: scopedEvents.where((e) => e.hasFollowUp).length,
      clientCount: clientCount,
      income: summary.income,
      expenses: summary.expenses,
      recordsByKind: [
        for (final kind in RecordKinds.all) (kind, byKind[kind] ?? 0),
      ],
      recordsByHerd: [
        for (final herd in herds)
          HerdActivity(
            herdId: herd.id,
            herdName: herd.name,
            recordCount: byHerd[herd.id] ?? 0,
          ),
      ],
      recordsByMonth: _lastMonths(scopedEvents, today),
      animalsBySpecies: _bySpecies(scoped),
      activitiesByStatus: [
        for (final status in const [
          ActivityStatuses.pending,
          ActivityStatuses.scheduled,
          ActivityStatuses.completed,
        ])
          (
            status,
            activities
                .where((a) => a.status.toLowerCase() == status.toLowerCase())
                .length,
          ),
      ],
    );
  }

  static List<MonthCount> _lastMonths(
    List<HealthEvent> events,
    DateTime today,
  ) {
    // Month 0 is the current one; the list runs from the oldest to it.
    final months = [
      for (var back = analyticsMonths - 1; back >= 0; back--)
        DateTime(today.year, today.month - back),
    ];
    final counts = <(int, int), int>{};
    for (final event in events) {
      final day = parseApiDay(event.date);
      if (day != null) {
        counts.update((day.year, day.month), (n) => n + 1, ifAbsent: () => 1);
      }
    }
    return [
      for (final month in months)
        MonthCount(
          month.year,
          month.month,
          counts[(month.year, month.month)] ?? 0,
        ),
    ];
  }

  static List<(String, int)> _bySpecies(List<Animal> animals) {
    final counts = <String, int>{};
    final labels = <String, String>{};
    for (final animal in animals) {
      final label = animal.species.trim();
      if (label.isEmpty) continue;
      final key = label.toLowerCase();
      labels.putIfAbsent(key, () => label);
      counts.update(key, (n) => n + 1, ifAbsent: () => 1);
    }
    final entries = [
      for (final entry in counts.entries) (labels[entry.key]!, entry.value),
    ];
    // The most numerous first; ties keep alphabetical order so the chart does not jump.
    entries.sort((a, b) {
      final byCount = b.$2.compareTo(a.$2);
      return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
    });
    return entries;
  }
}
