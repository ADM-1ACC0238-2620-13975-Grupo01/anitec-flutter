// Feature context: financial movements list, summary and filters.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/home/home_controller.dart';
import '../../core/designsystem/components.dart';
import '../../core/i18n/error_messages.dart';
import '../../core/sync/sync_banner.dart';
import '../../core/util/iso_date.dart';
import '../../l10n/app_localizations.dart';
import '../domain/financial_record.dart';
import '../financial_routes.dart';
import 'financial_controllers.dart';
import 'financial_labels.dart';
import 'financial_record_card.dart';

/// Income and expenses of the rancher: totals, filters and the list. Everything comes from the local
/// cache, so it works offline; pulling refreshes it from the API.
class FinancialScreen extends ConsumerWidget {
  const FinancialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(financialViewProvider);
    final controller = ref.read(financialListControllerProvider.notifier);
    ref.listen(financialListControllerProvider, (_, state) {
      final error = state.error;
      if (error == null) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
      controller.errorShown();
    });
    final refreshing = ref.watch(
      financialListControllerProvider.select((s) => s.refreshing),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.financialNavTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(FinancialPaths.create),
        icon: const Icon(Icons.add),
        label: Text(l10n.financialNew),
      ),
      body: RefreshIndicator(
        onRefresh: controller.refresh,
        child: view == null
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  if (refreshing)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                ],
              )
            : _Content(view: view),
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({required this.view});

  final FinancialView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final filter = ref.watch(financialFilterProvider);
    final summary = view.summary;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        const SyncBanner(),
        Text(l10n.financialTitle, style: theme.textTheme.headlineSmall),
        Text(
          l10n.financialSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: MetricCard(
                label: l10n.financialIncome,
                value: formatSoles(l10n, summary.income),
                icon: Icons.trending_up,
              ),
            ),
            Expanded(
              child: MetricCard(
                label: l10n.financialExpenses,
                value: formatSoles(l10n, summary.expenses),
                icon: Icons.trending_down,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        MetricCard(
          label: l10n.financialBalance,
          value: formatSoles(l10n, summary.balance),
          icon: Icons.account_balance,
          caption: filter.isActive ? l10n.financialSummaryFiltered : null,
        ),
        const SizedBox(height: 12),
        const _Filters(),
        const SizedBox(height: 12),
        if (view.visible.isEmpty)
          EmptyState(
            filter.isActive && view.all.isNotEmpty
                ? l10n.financialEmptyFiltered
                : l10n.financialEmpty,
          ),
        for (final record in view.visible)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FinancialRecordCard(
              key: ValueKey(record.id),
              record: record,
              onDetail: () => _showDetail(context, record),
              onEdit: () => context.push(FinancialPaths.edit(record.id)),
              onDelete: () => _confirmDelete(context, ref, record),
            ),
          ),
      ],
    );
  }

  Future<void> _showDetail(BuildContext context, FinancialRecord record) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget row(String label, String value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(value, style: theme.textTheme.bodyLarge),
      ],
    );
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.financialDetailTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              row(l10n.financialType, financialTypeLabel(l10n, record.type)),
              row(
                l10n.financialCategory,
                financialCategoryLabel(l10n, record.category),
              ),
              row(l10n.financialAmount, formatSoles(l10n, record.amount)),
              row(
                l10n.financialDate,
                record.date.isEmpty ? '-' : displayApiDay(record.date),
              ),
              row(
                l10n.financialDescription,
                record.description.trim().isEmpty ? '-' : record.description,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.financialClose),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    FinancialRecord record,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.financialConfirmDeleteTitle),
        content: Text(l10n.financialConfirmDelete),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.financialDelete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(financialListControllerProvider.notifier).delete(record);
    }
  }
}

/// Type chips, a category menu and a date range.
class _Filters extends ConsumerWidget {
  const _Filters();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filter = ref.watch(financialFilterProvider);
    final controller = ref.read(financialFilterProvider.notifier);
    final range = filter.from == null && filter.to == null
        ? l10n.financialFilterDates
        : l10n.financialFilterRange(filter.from ?? '…', filter.to ?? '…');
    return AniTecPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(
            l10n.financialFilterTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(l10n.financialFilterAll),
                selected: filter.type == null,
                onSelected: (_) => controller.setType(null),
              ),
              for (final type in FinancialTypes.all)
                ChoiceChip(
                  label: Text(financialTypeLabel(l10n, type)),
                  selected: filter.type == type,
                  onSelected: (_) => controller.setType(type),
                ),
            ],
          ),
          DropdownButtonFormField<String?>(
            key: ValueKey('category-${filter.category}'),
            initialValue: filter.category,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.financialCategory),
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(l10n.financialFilterAll),
              ),
              for (final category in FinancialCategories.all)
                DropdownMenuItem<String?>(
                  value: category,
                  child: Text(financialCategoryLabel(l10n, category)),
                ),
            ],
            onChanged: controller.setCategory,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () => _pickRange(context, ref),
                icon: const Icon(Icons.date_range),
                label: Text(range),
              ),
              if (filter.isActive)
                TextButton(
                  onPressed: controller.clear,
                  child: Text(l10n.financialFilterClear),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickRange(BuildContext context, WidgetRef ref) async {
    final filter = ref.read(financialFilterProvider);
    final today = ref.read(clockProvider)();
    final from = filter.from == null ? null : parseApiDay(filter.from!);
    final to = filter.to == null ? null : parseApiDay(filter.to!);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(today.year + 5),
      initialDateRange: from != null && to != null
          ? DateTimeRange(start: from, end: to)
          : null,
      locale: Localizations.localeOf(context),
    );
    if (picked == null) return;
    ref
        .read(financialFilterProvider.notifier)
        .setDates(isoDay(picked.start), isoDay(picked.end));
  }
}
