// Feature context: reading history of one IoT device.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/designsystem/components.dart';
import '../../core/i18n/error_messages.dart';
import '../../l10n/app_localizations.dart';
import '../devices_providers.dart';
import '../domain/device.dart';
import 'devices_controllers.dart';
import 'devices_labels.dart';

/// Latest reading and full history of one device. Both come from the server on every refresh.
class DeviceHistoryScreen extends ConsumerWidget {
  const DeviceHistoryScreen({super.key, required this.deviceId});

  final int deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = deviceHistoryControllerProvider(deviceId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final name = ref
        .watch(devicesProvider)
        .value
        ?.where((d) => d.id == deviceId)
        .firstOrNull
        ?.name;
    ref.listen(provider, (_, next) {
      final error = next.error;
      if (error == null) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
      controller.errorShown();
    });

    return Scaffold(
      appBar: AppBar(title: Text(name ?? l10n.devicesHistoryTitle)),
      body: RefreshIndicator(
        onRefresh: controller.refresh,
        child: state.loading
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              )
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  _LatestReading(reading: state.latest),
                  const SizedBox(height: 16),
                  Text(
                    l10n.devicesHistoryTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (state.readings.isEmpty)
                    EmptyState(l10n.devicesHistoryEmpty)
                  else
                    for (final reading in state.readings)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ReadingRow(reading: reading),
                      ),
                ],
              ),
      ),
    );
  }
}

class _LatestReading extends StatelessWidget {
  const _LatestReading({required this.reading});

  final DeviceReading? reading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final latest = reading;
    return Semantics(
      container: true,
      child: AniTecPanel(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(
                l10n.devicesLatestReading,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.secondary,
                ),
              ),
              if (latest == null)
                Text(l10n.devicesNoReadings, style: theme.textTheme.bodyMedium)
              else ...[
                Text(
                  formatReadingValue(latest),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.tertiary,
                  ),
                ),
                Text(
                  '${metricTypeLabel(l10n, latest.type)} · ${formatRecordedAt(latest.recordedAt)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ReadingRow extends StatelessWidget {
  const _ReadingRow({required this.reading});

  final DeviceReading reading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return MergeSemantics(
      child: AniTecPanel(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    metricTypeLabel(l10n, reading.type),
                    style: theme.textTheme.bodyMedium,
                  ),
                  Text(
                    formatRecordedAt(reading.recordedAt),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              formatReadingValue(reading),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.tertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
