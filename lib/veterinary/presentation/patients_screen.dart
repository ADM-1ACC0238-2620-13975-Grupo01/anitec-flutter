// Feature context: patients tab of the veterinarian.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/designsystem/components.dart';
import '../../l10n/app_localizations.dart';
import '../domain/vet_scope.dart';
import '../veterinary_paths.dart';
import 'animal_avatar.dart';
import 'animal_labels.dart';
import 'vet_controllers.dart';
import 'vet_data_view.dart';

/// Patients tab of the veterinarian: the animals of the clients who accepted them, filtered by client
/// and farm and searched by name, tag or breed. Grouped by client when all of them are shown.
class PatientsScreen extends ConsumerWidget {
  const PatientsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SafeArea(
      child: VetDataView(builder: (context, data) => _Patients(data: data)),
    ),
  );
}

class _Patients extends ConsumerStatefulWidget {
  const _Patients({required this.data});

  final VetData data;

  @override
  ConsumerState<_Patients> createState() => _PatientsState();
}

class _PatientsState extends ConsumerState<_Patients> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(
      text: ref.read(patientsFilterProvider).query,
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final data = widget.data;
    final accepted = VetScope.acceptedClients(data);
    if (accepted.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 320,
            child: EmptyState(l10n.veterinaryPatientsPickClient),
          ),
        ],
      );
    }

    final filter = ref.watch(patientsFilterProvider);
    final controller = ref.read(patientsFilterProvider.notifier);
    // A client or farm that is no longer there falls back to "all".
    final clientId = accepted.any((c) => c.rancherId == filter.clientId)
        ? filter.clientId
        : null;
    final herds = [
      for (final herd in VetScope.clientHerds(data))
        if (clientId != null && herd.ownerId == clientId) herd,
    ];
    final herdId = herds.any((h) => h.id == filter.herdId)
        ? filter.herdId
        : null;
    final patients = VetScope.patients(
      data,
      clientId: clientId,
      herdId: herdId,
      query: filter.query,
    );
    final farmCount = clientId == null
        ? VetScope.clientHerds(data).length
        : herdId == null
        ? herds.length
        : 1;
    final localeKey = Localizations.localeOf(context).languageCode;

    // Patients of one client come together under its name.
    final rows = <Widget>[];
    int? group;
    for (final patient in patients) {
      if (clientId == null && patient.ownerId != group) {
        group = patient.ownerId;
        rows.add(
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 2),
            child: Text(
              patient.ownerName,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        );
      }
      rows.add(_PatientCard(patient: patient));
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        DropdownMenu<int?>(
          key: ValueKey(('client', clientId, localeKey)),
          expandedInsets: EdgeInsets.zero,
          label: Text(l10n.veterinarySelectClient),
          leadingIcon: const Icon(Icons.people_outline),
          initialSelection: clientId,
          onSelected: controller.selectClient,
          dropdownMenuEntries: [
            DropdownMenuEntry<int?>(
              value: null,
              label: l10n.veterinaryAllClients,
            ),
            for (final client in accepted)
              DropdownMenuEntry<int?>(
                value: client.rancherId,
                label: client.rancherName,
              ),
          ],
        ),
        if (clientId != null) ...[
          const SizedBox(height: 10),
          DropdownMenu<int?>(
            key: ValueKey(('herd', clientId, herdId, localeKey)),
            expandedInsets: EdgeInsets.zero,
            label: Text(l10n.homeFarmFilter),
            leadingIcon: const Icon(Icons.home_work_outlined),
            initialSelection: herdId,
            onSelected: controller.selectHerd,
            dropdownMenuEntries: [
              DropdownMenuEntry<int?>(value: null, label: l10n.homeAllFarms),
              for (final herd in herds)
                DropdownMenuEntry<int?>(value: herd.id, label: herd.name),
            ],
          ),
        ],
        const SizedBox(height: 10),
        TextField(
          controller: _search,
          onChanged: controller.search,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            labelText: l10n.veterinarySearchPatients,
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.veterinaryPatientsContext(
            l10n.veterinaryFarmsCount(farmCount),
            l10n.veterinaryAnimalsCount(patients.length),
          ),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        if (patients.isEmpty)
          SizedBox(height: 200, child: EmptyState(l10n.veterinaryPatientsEmpty))
        else
          for (final row in rows) ...[row, const SizedBox(height: 10)],
      ],
    );
  }
}

/// Card of one patient: name, tag, species, breed and farm, its status and a shortcut to its history.
class _PatientCard extends StatelessWidget {
  const _PatientCard({required this.patient});

  final Patient patient;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final animal = patient.animal;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final details = [
      animal.species,
      animal.breed,
      patient.herdName,
    ].where((text) => text.isNotEmpty).join(' · ');
    return AniTecPanel(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Row(
            spacing: 12,
            children: [
              const AnimalAvatar(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(animal.name, style: theme.textTheme.titleSmall),
                    if (animal.tag.isNotEmpty) Text(animal.tag, style: muted),
                    if (details.isNotEmpty) Text(details, style: muted),
                  ],
                ),
              ),
              StatusTag(
                animalStatusLabel(l10n, animal),
                animalStatusSeverity(animal),
              ),
            ],
          ),
          OutlinedButton.icon(
            onPressed: () => context.push(patientHistoryLocation(animal.id)),
            icon: const Icon(Icons.history),
            label: Text(l10n.veterinaryViewHistory),
          ),
        ],
      ),
    );
  }
}
