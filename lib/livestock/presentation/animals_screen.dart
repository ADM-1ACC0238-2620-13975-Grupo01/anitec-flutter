// Feature context: animals tab of the rancher (US-008, US-012).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/designsystem/components.dart';
import '../../core/designsystem/status_colors.dart';
import '../../core/i18n/error_messages.dart';
import '../../core/outbox/pending_sync.dart';
import '../../core/session/session_controller.dart';
import '../../core/session/user_session.dart';
import '../../l10n/app_localizations.dart';
import '../domain/animal_options.dart';
import '../domain/animal_search.dart';
import '../domain/animal_status.dart';
import '../livestock_providers.dart';
import '../livestock_routes.dart';
import 'animal_list_controller.dart';
import 'livestock_labels.dart';
import 'livestock_widgets.dart';

/// Animals tab of the rancher: the cached animals with search and filters, multi-select with bulk
/// actions, pull to refresh, and a button to register one.
class AnimalsScreen extends ConsumerWidget {
  const AnimalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(animalListControllerProvider);
    final controller = ref.read(animalListControllerProvider.notifier);
    final canEdit = switch (ref.watch(sessionControllerProvider)) {
      SignedIn(:final session) => session.role == UserRole.rancher,
      _ => false,
    };

    ref.listen(animalListControllerProvider, (_, next) {
      final text = next.error != null
          ? appErrorMessage(l10n, next.error!)
          : switch (next.notice) {
              AnimalListNotice.saved => l10n.livestockSaved,
              AnimalListNotice.archived => l10n.livestockArchived,
              AnimalListNotice.restored => l10n.livestockRestored,
              AnimalListNotice.deleted => l10n.livestockDeleted,
              null => null,
            };
      if (text != null) {
        showMessage(context, text);
        controller.clearMessage();
      }
    });

    final animals = ref.watch(animalsProvider).value;
    final herds = ref.watch(herdsProvider).value;
    final corrals = ref.watch(corralsProvider).value;
    final loaded = animals != null && herds != null && corrals != null;

    final all = loaded ? viewsOf(animals, herds, corrals) : <AnimalView>[];
    final inList = [
      for (final view in all)
        if (view.animal.isArchived == state.showArchived) view,
    ];
    final shown = filterAnimals(inList, state.filters);
    final archivedCount = all.where((v) => v.animal.isArchived).length;
    final existing = {for (final view in all) view.animal.id};
    final selected = state.selectedIds.intersection(existing);

    return Scaffold(
      floatingActionButton: canEdit && selected.isEmpty
          ? FloatingActionButton.extended(
              onPressed: () => context.push(animalNewLocation),
              icon: const Icon(Icons.add),
              label: Text(l10n.livestockAnimalsNew),
            )
          : null,
      body: Column(
        children: [
          if (selected.isNotEmpty)
            _SelectionBar(
              count: selected.length,
              showArchived: state.showArchived,
              working: state.working,
              onClose: controller.clearSelection,
              onSelectAll: () =>
                  controller.selectAll([for (final v in shown) v.animal.id]),
              onChangeStatus: () =>
                  _changeStatus(context, ref, selected.length),
              onArchive: () => _archive(context, ref, selected.length),
              onDelete: () => _delete(context, ref, selected.length),
            )
          else
            _SearchHeader(
              archivedCount: archivedCount,
              shown: shown.length,
              total: inList.length,
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.refresh,
              child: !loaded
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        Padding(
                          padding: EdgeInsets.all(48),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      ],
                    )
                  : shown.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: 240,
                          child: EmptyState(
                            inList.isNotEmpty
                                ? l10n.livestockAnimalsEmptySearch
                                : state.showArchived
                                ? l10n.livestockAnimalsArchivedEmpty
                                : l10n.livestockAnimalsEmpty,
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      itemCount: shown.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final view = shown[index];
                        final id = view.animal.id;
                        return _AnimalRow(
                          view: view,
                          selected: selected.contains(id),
                          selectionMode: selected.isNotEmpty,
                          canSelect: canEdit && !id.isPendingSync,
                          onTap: () => selected.isNotEmpty
                              ? controller.toggleSelection(id)
                              : context.push(animalDetailLocation(id)),
                          onLongPress: () {
                            if (canEdit) controller.toggleSelection(id);
                          },
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _changeStatus(
    BuildContext context,
    WidgetRef ref,
    int count,
  ) async {
    final l10n = AppLocalizations.of(context);
    final status = await showDialog<AnimalStatus>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.livestockStatusDialogTitle),
        children: [
          for (final status in AnimalStatus.selectable)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, status),
              child: Align(
                alignment: Alignment.centerLeft,
                child: StatusTag(
                  statusLabel(l10n, status.apiValue),
                  severityOf(status),
                ),
              ),
            ),
        ],
      ),
    );
    if (status == null || !context.mounted) return;
    final confirmed = await confirmAction(
      context,
      title: l10n.livestockChangeStatus,
      message: l10n.livestockConfirmStatus(
        count,
        statusLabel(l10n, status.apiValue),
      ),
      confirmLabel: l10n.livestockSave,
    );
    if (confirmed) {
      await ref
          .read(animalListControllerProvider.notifier)
          .changeStatus(status);
    }
  }

  Future<void> _archive(BuildContext context, WidgetRef ref, int count) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmAction(
      context,
      title: l10n.livestockArchive,
      message: l10n.livestockConfirmArchiveMany(count),
      confirmLabel: l10n.livestockArchive,
    );
    if (confirmed) {
      await ref.read(animalListControllerProvider.notifier).archiveSelected();
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, int count) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmAction(
      context,
      title: l10n.livestockConfirmDeleteTitle,
      message: l10n.livestockConfirmDeleteMany(count),
      confirmLabel: l10n.livestockDelete,
      destructive: true,
    );
    if (confirmed) {
      await ref.read(animalListControllerProvider.notifier).deleteSelected();
    }
  }
}

/// Search box, active/archived switch and filters.
class _SearchHeader extends ConsumerWidget {
  const _SearchHeader({
    required this.archivedCount,
    required this.shown,
    required this.total,
  });

  final int archivedCount;
  final int shown;
  final int total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(animalListControllerProvider);
    final controller = ref.read(animalListControllerProvider.notifier);
    final filters = state.filters;
    final herds = ref.watch(herdsProvider).value ?? const [];
    final corrals = [
      for (final corral in ref.watch(corralsProvider).value ?? const [])
        if (filters.herdId == null || corral.herdId == filters.herdId) corral,
    ];
    final activeFilters = [
      filters.herdId,
      filters.corralId,
      filters.species,
      filters.status,
    ].nonNulls.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                selected: !state.showArchived,
                onSelected: (_) => controller.setShowArchived(false),
                label: Text(l10n.livestockTabActive),
              ),
              FilterChip(
                selected: state.showArchived,
                onSelected: (_) => controller.setShowArchived(true),
                label: Text(l10n.livestockTabArchived(archivedCount)),
              ),
            ],
          ),
          TextField(
            onChanged: controller.setQuery,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              labelText: l10n.livestockSearch,
              hintText: l10n.livestockSearchHint,
              suffixIcon: const Icon(Icons.search),
            ),
          ),
          Theme(
            data: theme.copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              title: Text(
                activeFilters == 0
                    ? l10n.livestockFilters
                    : '${l10n.livestockFilters} ($activeFilters)',
              ),
              children: [
                Column(
                  spacing: 12,
                  children: [
                    _FilterDropdown<int>(
                      fieldKey: ValueKey('herd-${filters.herdId}'),
                      label: l10n.livestockFilterHerd,
                      allLabel: l10n.livestockAllHerds,
                      value: filters.herdId,
                      options: [for (final herd in herds) herd.id],
                      optionLabel: (id) =>
                          herds.firstWhere((h) => h.id == id).name,
                      onChanged: controller.setHerd,
                    ),
                    _FilterDropdown<int>(
                      fieldKey: ValueKey(
                        'corral-${filters.herdId}-${filters.corralId}',
                      ),
                      label: l10n.livestockFilterCorral,
                      allLabel: l10n.livestockAllCorrals,
                      value: filters.corralId,
                      options: [for (final corral in corrals) corral.id],
                      optionLabel: (id) =>
                          corrals.firstWhere((c) => c.id == id).name,
                      onChanged: controller.setCorral,
                    ),
                    _FilterDropdown<String>(
                      fieldKey: ValueKey('species-${filters.species}'),
                      label: l10n.livestockFilterSpecies,
                      allLabel: l10n.livestockAllSpecies,
                      value: filters.species,
                      options: LivestockOptions.species,
                      optionLabel: (value) => speciesLabel(l10n, value),
                      onChanged: controller.setSpecies,
                    ),
                    _FilterDropdown<AnimalStatus>(
                      fieldKey: ValueKey('status-${filters.status}'),
                      label: l10n.livestockFilterStatus,
                      allLabel: l10n.livestockAllStatuses,
                      value: filters.status,
                      options: [
                        ...AnimalStatus.selectable,
                        if (state.showArchived) AnimalStatus.archived,
                      ],
                      optionLabel: (status) =>
                          statusLabel(l10n, status.apiValue),
                      onChanged: controller.setStatus,
                    ),
                    if (activeFilters > 0)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: controller.clearFilters,
                          child: Text(l10n.livestockClearFilters),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            l10n.livestockAnimalsCount(shown, total),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterDropdown<T> extends StatelessWidget {
  const _FilterDropdown({
    required this.fieldKey,
    required this.label,
    required this.allLabel,
    required this.value,
    required this.options,
    required this.optionLabel,
    required this.onChanged,
  });

  final Key fieldKey;
  final String label;
  final String allLabel;
  final T? value;
  final List<T> options;
  final String Function(T option) optionLabel;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T?>(
    key: fieldKey,
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      DropdownMenuItem<T?>(value: null, child: Text(allLabel)),
      for (final option in options)
        DropdownMenuItem<T?>(value: option, child: Text(optionLabel(option))),
    ],
    onChanged: onChanged,
  );
}

/// Replaces the search area while animals are selected.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({
    required this.count,
    required this.showArchived,
    required this.working,
    required this.onClose,
    required this.onSelectAll,
    required this.onChangeStatus,
    required this.onArchive,
    required this.onDelete,
  });

  final int count;
  final bool showArchived;
  final bool working;
  final VoidCallback onClose;
  final VoidCallback onSelectAll;
  final VoidCallback onChangeStatus;
  final VoidCallback onArchive;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: AniTecPanel(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          children: [
            IconButton(
              tooltip: l10n.livestockClearSelection,
              onPressed: onClose,
              icon: const Icon(Icons.close),
            ),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  l10n.livestockSelectedCount(count),
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ),
            if (working)
              const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else ...[
              IconButton(
                tooltip: l10n.livestockSelectAll,
                onPressed: onSelectAll,
                icon: const Icon(Icons.done_all),
              ),
              IconButton(
                tooltip: showArchived
                    ? l10n.livestockRestoreSelected
                    : l10n.livestockChangeStatus,
                onPressed: onChangeStatus,
                icon: const Icon(Icons.swap_horiz),
              ),
              if (!showArchived)
                IconButton(
                  tooltip: l10n.livestockArchiveSelected,
                  onPressed: onArchive,
                  icon: const Icon(Icons.archive_outlined),
                ),
              IconButton(
                tooltip: l10n.livestockDeleteSelected,
                onPressed: onDelete,
                icon: Icon(
                  Icons.delete_outline,
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnimalRow extends StatelessWidget {
  const _AnimalRow({
    required this.view,
    required this.selected,
    required this.selectionMode,
    required this.canSelect,
    required this.onTap,
    required this.onLongPress,
  });

  final AnimalView view;
  final bool selected;
  final bool selectionMode;
  final bool canSelect;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final animal = view.animal;
    final place = [
      if (animal.species.isNotEmpty) speciesLabel(l10n, animal.species),
      if (view.herdName.isNotEmpty) view.herdName,
      view.corralName ?? l10n.livestockNoCorral,
    ].join(' · ');
    return Semantics(
      selected: selected,
      child: Material(
        color: selected
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.6)
            : theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              spacing: 12,
              children: [
                if (selectionMode && canSelect)
                  Checkbox(value: selected, onChanged: (_) => onTap()),
                AnimalPhoto(imagePath: animal.imageUrl),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (animal.id.isPendingSync)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: StatusTag(
                            l10n.recordPendingSync,
                            Severity.info,
                          ),
                        ),
                      Text(
                        animal.name,
                        style: theme.textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        animal.tag,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                        maxLines: 1,
                      ),
                      Text(
                        place,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 110),
                  child: StatusTag(
                    statusLabel(l10n, animal.status),
                    severityOf(animal.healthStatus),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
