// Feature context: create and edit form of an IoT device.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/error_messages.dart';
import '../../l10n/app_localizations.dart';
import '../devices_providers.dart';
import '../domain/device.dart';
import 'devices_controllers.dart';
import 'devices_labels.dart';

/// Form of a device. Saving needs a connection, because devices are not queued offline.
class DeviceFormScreen extends ConsumerStatefulWidget {
  const DeviceFormScreen({super.key, this.deviceId});

  /// Device to edit, or null for a new one.
  final int? deviceId;

  @override
  ConsumerState<DeviceFormScreen> createState() => _DeviceFormScreenState();
}

class _DeviceFormScreenState extends ConsumerState<DeviceFormScreen> {
  final _name = TextEditingController();
  final _serial = TextEditingController();

  late final _provider = deviceFormControllerProvider(widget.deviceId);

  @override
  void initState() {
    super.initState();
    final state = ref.read(_provider);
    _name.text = state.name;
    _serial.text = state.serialNumber;
  }

  @override
  void dispose() {
    _name.dispose();
    _serial.dispose();
    super.dispose();
  }

  void _syncText(TextEditingController field, String value) {
    if (field.text != value) field.text = value;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final controller = ref.read(_provider.notifier);
    final state = ref.watch(_provider);
    final herds = ref.watch(deviceHerdsProvider).value ?? const [];
    final animals = ref.watch(deviceAnimalsProvider).value ?? const [];

    ref.listen(_provider, (previous, next) {
      // The edit loads after the first frame: the fields follow the state. While the user types, the
      // text already equals the state and nothing changes.
      _syncText(_name, next.name);
      _syncText(_serial, next.serialNumber);
      if (next.done && previous?.done != true) {
        Navigator.of(context).maybePop();
      }
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
        controller.errorShown();
      }
    });

    final required = l10n.errorFieldRequired;
    final title = widget.deviceId == null
        ? l10n.devicesFormNew
        : l10n.devicesFormEdit;
    final types = _withCurrent(DeviceTypes.all, state.type);
    final statuses = _withCurrent(DeviceStatuses.all, state.status);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.devicesFormSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              onChanged: controller.setName,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.devicesName,
                hintText: l10n.devicesNameHint,
                errorText: state.showErrors && state.nameMissing
                    ? required
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: ValueKey('type-${state.type}'),
              initialValue: state.type,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.devicesType),
              items: [
                for (final type in types)
                  DropdownMenuItem(
                    value: type,
                    child: Text(deviceTypeLabel(l10n, type)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) controller.setType(value);
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _serial,
              onChanged: controller.setSerialNumber,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                labelText: l10n.devicesSerial,
                hintText: l10n.devicesSerialHint,
                errorText: state.showErrors && state.serialMissing
                    ? required
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: ValueKey('status-${state.status}'),
              initialValue: state.status,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.devicesStatus),
              items: [
                for (final status in statuses)
                  DropdownMenuItem(
                    value: status,
                    child: Text(deviceStatusLabel(l10n, status)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) controller.setStatus(value);
              },
            ),
            const SizedBox(height: 16),
            Text(l10n.devicesAssignTo, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l10n.devicesFarm),
                  selected: state.target == DeviceTarget.herd,
                  onSelected: (_) => controller.setTarget(DeviceTarget.herd),
                ),
                ChoiceChip(
                  label: Text(l10n.devicesAnimal),
                  selected: state.target == DeviceTarget.animal,
                  onSelected: (_) => controller.setTarget(DeviceTarget.animal),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (state.target == DeviceTarget.herd)
              DropdownButtonFormField<int>(
                key: ValueKey('herd-${state.herdId}'),
                initialValue: herds.any((h) => h.id == state.herdId)
                    ? state.herdId
                    : null,
                isExpanded: true,
                hint: Text(l10n.devicesSelect),
                decoration: InputDecoration(
                  labelText: l10n.devicesFarm,
                  errorText: state.showErrors && state.targetMissing
                      ? required
                      : null,
                ),
                items: [
                  for (final herd in herds)
                    DropdownMenuItem(value: herd.id, child: Text(herd.name)),
                ],
                onChanged: (value) {
                  if (value != null) controller.setHerd(value);
                },
              )
            else
              DropdownButtonFormField<int>(
                key: ValueKey('animal-${state.animalId}'),
                initialValue: animals.any((a) => a.id == state.animalId)
                    ? state.animalId
                    : null,
                isExpanded: true,
                hint: Text(l10n.devicesSelect),
                decoration: InputDecoration(
                  labelText: l10n.devicesAnimal,
                  errorText: state.showErrors && state.targetMissing
                      ? required
                      : null,
                ),
                items: [
                  for (final animal in animals)
                    DropdownMenuItem(
                      value: animal.id,
                      child: Text(
                        animal.tag.isEmpty
                            ? animal.name
                            : '${animal.name} (${animal.tag})',
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) controller.setAnimal(value);
                },
              ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: state.saving ? null : controller.save,
              child: state.saving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.devicesSave),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(l10n.devicesCancel),
            ),
          ],
        ),
      ),
    );
  }

  /// A value the API holds that the app does not offer (free text) is kept as an option.
  List<String> _withCurrent(List<String> options, String current) =>
      options.contains(current) || current.isEmpty
      ? options
      : [...options, current];
}
