// Feature context: health records tab (US-014).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/designsystem/components.dart';
import '../../core/designsystem/status_colors.dart';
import '../../core/i18n/error_messages.dart';
import '../../core/network/app_error.dart';
import '../../l10n/app_localizations.dart';
import '../../livestock/domain/livestock.dart';
import '../domain/health_event.dart';
import '../sanitary_providers.dart';
import '../sanitary_routes.dart';
import 'health_list_controller.dart';
import 'health_record_card.dart';

/// Health tab for both roles: the cached records with filters by type and animal, pull-to-refresh, a
/// button to add one, and edit and delete on each record. It reads the local cache, so it shows data at
/// once and offline.
class HealthScreen extends ConsumerWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(healthListControllerProvider);
    final controller = ref.read(healthListControllerProvider.notifier);
    final items = ref.watch(healthItemsProvider);
    final animals = ref.watch(healthAnimalsProvider).value ?? const <Animal>[];
    final error = state.error;
    final all = items.value ?? const <HealthItem>[];
    final shown = state.filters.apply(all);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              if (error != null) ...[
                StatusBanner(
                  message: appErrorMessage(l10n, error),
                  severity: Severity.warn,
                  icon: error is NetworkError
                      ? Icons.wifi_off
                      : Icons.error_outline,
                  actionLabel: l10n.commonRetry,
                  onAction: controller.refresh,
                ),
                const SizedBox(height: 12),
              ],
              if (all.isNotEmpty) ...[
                _Filters(
                  filters: state.filters,
                  animals: animals,
                  onType: controller.onTypeSelected,
                  onAnimal: controller.onAnimalSelected,
                ),
                const SizedBox(height: 12),
              ],
              if (items.isLoading || (all.isEmpty && state.refreshing))
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (all.isEmpty)
                EmptyState(l10n.sanitaryEmpty)
              else if (shown.isEmpty)
                EmptyState(l10n.sanitaryNoMatches)
              else
                for (final item in shown) ...[
                  HealthRecordCard(
                    key: ValueKey(item.event.id),
                    event: item.event,
                    animalName: item.animalName,
                    onEdit: () => context.push(
                      healthFormLocation(eventId: item.event.id),
                    ),
                    onDelete: () => _confirmDelete(context, ref, item.event),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(healthFormLocation()),
        icon: const Icon(Icons.add),
        label: Text(l10n.sanitaryNew),
      ),
    );
  }

  /// Asks before deleting and reports the outcome; a record that changed elsewhere stays, with the
  /// server's copy in the cache.
  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    HealthEvent event,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.sanitaryDeleteTitle),
        content: Text(l10n.sanitaryDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.sanitaryDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    String message;
    try {
      await ref
          .read(sanitaryRepositoryProvider)
          .delete(event.id, version: event.version);
      message = l10n.sanitaryDeleted;
    } on AppException catch (e) {
      message = appErrorMessage(l10n, e.error);
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Type chips and the animal selector.
class _Filters extends StatelessWidget {
  const _Filters({
    required this.filters,
    required this.animals,
    required this.onType,
    required this.onAnimal,
  });

  final HealthFilters filters;
  final List<Animal> animals;
  final ValueChanged<String?> onType;
  final ValueChanged<int?> onAnimal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sorted = [...animals]..sort((a, b) => a.name.compareTo(b.name));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8,
            children: [
              ChoiceChip(
                label: Text(l10n.sanitaryFilterAllTypes),
                selected: filters.type == null,
                onSelected: (_) => onType(null),
              ),
              for (final type in HealthTypes.all)
                ChoiceChip(
                  label: Text(healthTypeLabel(l10n, type)),
                  selected: filters.type == type,
                  onSelected: (_) => onType(type),
                ),
            ],
          ),
        ),
        DropdownButtonFormField<int?>(
          initialValue: filters.animalId,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.sanitaryFilterAnimal,
            isDense: true,
          ),
          items: [
            DropdownMenuItem(
              value: null,
              child: Text(l10n.sanitaryFilterAllAnimals),
            ),
            for (final animal in sorted)
              DropdownMenuItem(value: animal.id, child: Text(animal.name)),
          ],
          onChanged: onAnimal,
        ),
      ],
    );
  }
}
