// Feature context: IoT devices list.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/designsystem/components.dart';
import '../../core/i18n/error_messages.dart';
import '../../l10n/app_localizations.dart';
import '../devices_routes.dart';
import 'devices_controllers.dart';
import 'devices_labels.dart';

/// The devices linked to the farms and animals of the user, with their latest reading. Everything
/// comes from the local cache; pulling refreshes it. Only a rancher can add, edit or delete.
class DevicesScreen extends ConsumerWidget {
  const DevicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final items = ref.watch(deviceItemsProvider);
    final canManage = ref.watch(canManageDevicesProvider);
    final controller = ref.read(devicesListControllerProvider.notifier);
    ref.listen(devicesListControllerProvider, (_, state) {
      final error = state.error;
      if (error == null) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
      controller.errorShown();
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.devicesNavTitle)),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => context.push(DevicesPaths.create),
              icon: const Icon(Icons.add),
              label: Text(l10n.devicesNew),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: controller.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            Text(l10n.devicesTitle, style: theme.textTheme.headlineSmall),
            Text(
              l10n.devicesSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (items == null)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (items.isEmpty)
              EmptyState(l10n.devicesEmpty)
            else
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _DeviceCard(
                    key: ValueKey(item.device.id),
                    item: item,
                    canManage: canManage,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _DeviceCard extends ConsumerWidget {
  const _DeviceCard({super.key, required this.item, required this.canManage});

  final DeviceItem item;
  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final device = item.device;
    final location = item.animalName != null
        ? l10n.devicesLocationAnimal(item.animalName!)
        : item.herdName != null
        ? l10n.devicesLocationFarm(item.herdName!)
        : l10n.devicesUnassigned;
    final reading = device.reading;
    final latest = reading == null
        ? l10n.devicesNoReadings
        : '${metricTypeLabel(l10n, reading.type)}: ${formatReadingValue(reading)}';
    Widget detail(String label, String value) => Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label: ',
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
          TextSpan(text: value, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
    return AniTecPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(device.name, style: theme.textTheme.titleSmall),
                    Text(
                      deviceTypeLabel(l10n, device.type),
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              StatusTag(
                deviceStatusLabel(l10n, device.status),
                deviceStatusSeverity(device.status),
              ),
            ],
          ),
          detail(l10n.devicesSerial, device.serialNumber),
          detail(l10n.devicesLocation, location),
          detail(
            l10n.devicesReadings,
            l10n.devicesReadingsCount(device.readingCount),
          ),
          detail(l10n.devicesLatest, latest),
          Wrap(
            spacing: 4,
            children: [
              TextButton.icon(
                onPressed: () => context.push(DevicesPaths.history(device.id)),
                icon: const Icon(Icons.history),
                label: Text(l10n.devicesHistory),
              ),
              if (canManage) ...[
                TextButton.icon(
                  onPressed: () => context.push(DevicesPaths.edit(device.id)),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l10n.devicesEdit),
                ),
                TextButton.icon(
                  onPressed: () => _confirmDelete(context, ref),
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.devicesDelete),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.devicesConfirmDeleteTitle),
        content: Text(l10n.devicesConfirmDelete(item.device.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.devicesCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.devicesDelete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(devicesListControllerProvider.notifier)
          .delete(item.device);
    }
  }
}
