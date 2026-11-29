// Feature context: analytics screen, indicators and charts per role.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../activities/domain/activity.dart';
import '../../core/designsystem/components.dart';
import '../../core/i18n/error_messages.dart';
import '../../core/session/user_session.dart';
import '../../financial/presentation/financial_labels.dart';
import '../../l10n/app_localizations.dart';
import '../analytics_providers.dart';
import '../domain/analytics.dart';
import 'analytics_charts.dart';
import 'analytics_controller.dart';

/// Indicators and charts of the signed-in user, computed from the local cache, so they work offline.
/// A rancher sees animals, alerts, records and the balance with the herd status, species, records and
/// finance charts; a veterinarian sees clients, patients and records with records by type, visits by
/// farm and activities.
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final role = ref.watch(analyticsRoleProvider);
    final snapshot = ref.watch(analyticsSnapshotProvider);
    final controller = ref.read(analyticsRefreshProvider.notifier);
    ref.listen(analyticsRefreshProvider, (_, state) {
      final error = state.error;
      if (error == null) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
      controller.errorShown();
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.analyticsNavTitle)),
      body: RefreshIndicator(
        onRefresh: controller.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.analyticsTitle, style: theme.textTheme.headlineSmall),
            Text(
              l10n.analyticsSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (snapshot == null)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              Column(
                spacing: 12,
                children: [
                  ..._metrics(l10n, role, snapshot),
                  ..._charts(context, l10n, role, snapshot),
                ],
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _metrics(
    AppLocalizations l10n,
    UserRole role,
    AnalyticsSnapshot s,
  ) {
    Widget card(String label, String value, IconData icon, String caption) =>
        SizedBox(
          width: double.infinity,
          child: MetricCard(
            label: label,
            value: value,
            icon: icon,
            caption: caption,
          ),
        );
    if (role == UserRole.veterinarian) {
      return [
        card(
          l10n.analyticsClients,
          '${s.clientCount}',
          Icons.people_outline,
          l10n.analyticsFarmsFollowed(s.herdCount),
        ),
        card(
          l10n.analyticsPatients,
          '${s.animalCount}',
          Icons.pets,
          l10n.analyticsNeedAttention(s.attentionCount),
        ),
        card(
          l10n.analyticsRecords,
          '${s.recordCount}',
          Icons.description_outlined,
          l10n.analyticsPendingFollowUps(s.followUpCount),
        ),
      ];
    }
    return [
      card(
        l10n.analyticsAnimals,
        '${s.animalCount}',
        Icons.pets,
        l10n.analyticsActiveFarms(s.herdCount),
      ),
      card(
        l10n.analyticsAlerts,
        '${s.attentionCount}',
        Icons.warning_amber_outlined,
        l10n.analyticsHealthyCount(s.healthyCount),
      ),
      card(
        l10n.analyticsRecords,
        '${s.recordCount}',
        Icons.favorite_border,
        l10n.analyticsBalance(formatSoles(l10n, s.balance)),
      ),
    ];
  }

  List<Widget> _charts(
    BuildContext context,
    AppLocalizations l10n,
    UserRole role,
    AnalyticsSnapshot s,
  ) {
    final recordsByType = _ChartPanel(
      chip: l10n.analyticsChipHealth,
      title: l10n.analyticsRecordsByType,
      builder: (title) => ChartPanelBody(
        title: title,
        points: [
          for (final (kind, count) in s.recordsByKind)
            ChartPoint(_kindLabel(l10n, kind), count, ChartColors.green),
        ],
        showSwatches: false,
        chart: BarsChart(
          points: [
            for (final (kind, count) in s.recordsByKind)
              ChartPoint(_kindLabel(l10n, kind), count, ChartColors.green),
          ],
        ),
      ),
    );
    if (role == UserRole.veterinarian) {
      final byHerd = [
        for (final herd in s.recordsByHerd)
          ChartPoint(herd.herdName, herd.recordCount, ChartColors.blue),
      ];
      final byStatus = [
        for (final (status, count) in s.activitiesByStatus)
          ChartPoint(
            _activityStatusLabel(l10n, status),
            count,
            ChartColors.brown,
          ),
      ];
      return [
        recordsByType,
        _ChartPanel(
          chip: l10n.analyticsChipClients,
          title: l10n.analyticsVisitsByHerd,
          builder: (title) => byHerd.isEmpty
              ? Text(l10n.analyticsNoData)
              : ChartPanelBody(
                  title: title,
                  points: byHerd,
                  showSwatches: false,
                  chart: BarsChart(points: byHerd),
                ),
        ),
        _ChartPanel(
          chip: l10n.analyticsChipActivities,
          title: l10n.analyticsActivitiesByStatus,
          builder: (title) => ChartPanelBody(
            title: title,
            points: byStatus,
            showSwatches: false,
            chart: BarsChart(points: byStatus),
          ),
        ),
      ];
    }

    final status = [
      ChartPoint(
        l10n.analyticsStatusHealthy,
        s.healthyCount,
        ChartColors.green,
      ),
      ChartPoint(
        l10n.analyticsStatusObservation,
        s.observationCount,
        ChartColors.amber,
      ),
      ChartPoint(
        l10n.analyticsStatusInTreatment,
        s.treatmentCount,
        ChartColors.red,
      ),
      if (s.otherStatusCount > 0)
        ChartPoint(
          l10n.analyticsKindOther,
          s.otherStatusCount,
          ChartColors.sand,
        ),
    ];
    // The six most numerous species; a long tail would not fit under the bars.
    final species = [
      for (final (name, count) in s.animalsBySpecies.take(6))
        ChartPoint(name, count, ChartColors.brown),
    ];
    final locale = l10n.localeName;
    final months = [
      for (final month in s.recordsByMonth)
        ChartPoint(
          DateFormat.MMM(locale).format(DateTime(month.year, month.month)),
          month.count,
          ChartColors.blue,
        ),
    ];
    // The bars are in whole soles; the exact amounts are written under the chart.
    final finances = [
      ChartPoint(
        l10n.financialIncome,
        s.income.round(),
        ChartColors.green,
        valueText: formatSoles(l10n, s.income),
      ),
      ChartPoint(
        l10n.financialExpenses,
        s.expenses.round(),
        ChartColors.red,
        valueText: formatSoles(l10n, s.expenses),
      ),
    ];
    return [
      _ChartPanel(
        chip: l10n.analyticsChipProduction,
        title: l10n.analyticsHerdStatus,
        builder: (title) => ChartPanelBody(
          title: title,
          points: status,
          chart: DonutChart(points: status, centerText: '${s.animalCount}'),
        ),
      ),
      if (species.isNotEmpty)
        _ChartPanel(
          chip: l10n.analyticsChipProduction,
          title: l10n.analyticsAnimalsBySpecies,
          builder: (title) => ChartPanelBody(
            title: title,
            points: species,
            showSwatches: false,
            chart: BarsChart(points: species),
          ),
        ),
      recordsByType,
      _ChartPanel(
        chip: l10n.analyticsChipHealth,
        title: l10n.analyticsRecordsOverTime,
        builder: (title) => ChartPanelBody(
          title: title,
          points: months,
          showSwatches: false,
          chart: TrendChart(points: months, color: ChartColors.blue),
        ),
      ),
      _ChartPanel(
        chip: l10n.analyticsChipFinance,
        title: l10n.analyticsFinances,
        builder: (title) => ChartPanelBody(
          title: title,
          points: finances,
          chart: BarsChart(points: finances, axisWidth: 48),
        ),
      ),
    ];
  }

  String _kindLabel(AppLocalizations l10n, String kind) => switch (kind) {
    'Incidencia' => l10n.healthTypeIncident,
    'Vacuna' => l10n.healthTypeVaccine,
    'Revision' => l10n.healthTypeCheckup,
    'Tratamiento' => l10n.healthTypeTreatment,
    'Diagnostico' => l10n.healthTypeDiagnosis,
    _ => l10n.analyticsKindOther,
  };

  String _activityStatusLabel(AppLocalizations l10n, String status) =>
      switch (status) {
        ActivityStatuses.pending => l10n.activityStatusPending,
        ActivityStatuses.scheduled => l10n.activityStatusScheduled,
        ActivityStatuses.completed => l10n.activityStatusCompleted,
        _ => status,
      };
}

/// Panel with a chip and a title that hosts one chart.
class _ChartPanel extends StatelessWidget {
  const _ChartPanel({
    required this.chip,
    required this.title,
    required this.builder,
  });

  final String chip;
  final String title;
  final Widget Function(String title) builder;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: AniTecPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            SectionChip(chip),
            Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            builder(title),
          ],
        ),
      ),
    );
  }
}
