// Read-only veterinary projections derived from accepted clients and the locally authorized cache.

import '../../activities/domain/activity.dart';
import '../../livestock/domain/livestock.dart';
import '../../sanitary/domain/health_event.dart';
import 'vet_client.dart';

/// The cache as the veterinarian screens read it. The cache of the other modules holds the farms that
/// name the veterinarian too, so every rule here starts from the clients that ACCEPTED them.
class VetData {
  const VetData({
    required this.clients,
    required this.herds,
    required this.animals,
    required this.events,
    required this.activities,
    required this.today,
  });

  /// Every link of the veterinarian, whatever its state.
  final List<VetClient> clients;
  final List<Herd> herds;
  final List<Animal> animals;
  final List<HealthEvent> events;
  final List<Activity> activities;

  /// Day of the read; "upcoming" and "overdue" are relative to it.
  final DateTime today;

  /// Nothing was ever cached: no link, no farm, no animal, no record, no activity.
  bool get isEmpty =>
      clients.isEmpty &&
      herds.isEmpty &&
      animals.isEmpty &&
      events.isEmpty &&
      activities.isEmpty;
}

/// A client with figures computed from the animals and records the veterinarian can see.
class ClientSummary {
  const ClientSummary({
    required this.client,
    required this.farmNames,
    required this.animalCount,
    required this.speciesCount,
    required this.attentionCount,
    required this.recordCount,
    required this.followUpCount,
  });

  final VetClient client;
  final List<String> farmNames;
  final int animalCount;
  final int speciesCount;

  /// Animals under observation or in treatment.
  final int attentionCount;
  final int recordCount;
  final int followUpCount;
}

/// An animal of a client, with the farm and the owner it belongs to.
class Patient {
  const Patient({
    required this.animal,
    required this.herdName,
    required this.ownerId,
    required this.ownerName,
  });

  final Animal animal;
  final String herdName;
  final int ownerId;
  final String ownerName;
}

/// A health record together with the name of its animal.
class VetRecord {
  const VetRecord(this.event, this.animalName);

  final HealthEvent event;
  final String animalName;
}

/// Totals of the veterinarian dashboard.
class VetDashboard {
  const VetDashboard({
    required this.selectedClientId,
    required this.clientCount,
    required this.attentionCount,
    required this.recordCount,
    required this.followUpCount,
    required this.upcomingCount,
    required this.upcoming,
    required this.recent,
    required this.summaries,
  });

  /// Null for "all clients". A selection that is no longer a client falls back to null.
  final int? selectedClientId;
  final int clientCount;

  /// Patients under observation or in treatment.
  final int attentionCount;
  final int recordCount;
  final int followUpCount;
  final int upcomingCount;

  /// Next three activities, soonest first.
  final List<Activity> upcoming;

  /// Five most recent health records, newest first.
  final List<VetRecord> recent;

  /// A card per client, with all their states.
  final List<ClientSummary> summaries;
}

/// A patient with everything recorded about them.
class PatientHistory {
  const PatientHistory({
    required this.patient,
    required this.events,
    required this.activities,
  });

  final Patient patient;

  /// Health records of the animal, newest first.
  final List<HealthEvent> events;

  /// Activities about the rancher who owns the animal, soonest first.
  final List<Activity> activities;
}

/// Client-side rules of the veterinarian screens (US-021, US-023, US-024, US-036).
abstract final class VetScope {
  /// Clients who gave access.
  static List<VetClient> acceptedClients(VetData data) => [
    for (final client in data.clients)
      if (client.isAccepted) client,
  ];

  /// Farms of the clients who gave access. Farms that only name the veterinarian are not patients' farms.
  static List<Herd> clientHerds(VetData data) {
    final accepted = acceptedRancherIds(data.clients);
    return [
      for (final herd in data.herds)
        if (accepted.contains(herd.ownerId)) herd,
    ];
  }

  /// Active animals of the clients who gave access, by name. Archived animals left the active herd.
  static List<Patient> patients(
    VetData data, {
    int? clientId,
    int? herdId,
    String query = '',
  }) {
    final herds = {
      for (final herd in clientHerds(data))
        if ((clientId == null || herd.ownerId == clientId) &&
            (herdId == null || herd.id == herdId))
          herd.id: herd,
    };
    final owners = {
      for (final client in data.clients) client.rancherId: client.rancherName,
    };
    final term = query.trim().toLowerCase();
    final result = [
      for (final animal in data.animals)
        if (!animal.isArchived &&
            herds.containsKey(animal.herdId) &&
            _matches(animal, term))
          Patient(
            animal: animal,
            herdName: herds[animal.herdId]!.name,
            ownerId: herds[animal.herdId]!.ownerId,
            ownerName: owners[herds[animal.herdId]!.ownerId] ?? '',
          ),
    ];
    result.sort((a, b) {
      final byOwner = a.ownerName.toLowerCase().compareTo(
        b.ownerName.toLowerCase(),
      );
      return byOwner != 0
          ? byOwner
          : a.animal.name.toLowerCase().compareTo(b.animal.name.toLowerCase());
    });
    return result;
  }

  static bool _matches(Animal animal, String term) =>
      term.isEmpty ||
      animal.name.toLowerCase().contains(term) ||
      animal.tag.toLowerCase().contains(term) ||
      animal.breed.toLowerCase().contains(term);

  /// A summary per client, whatever the state. Only a client who accepted has figures: before that there
  /// is nothing to count, even if a farm names the veterinarian.
  static List<ClientSummary> summaries(VetData data) {
    final herdsByOwner = <int, List<Herd>>{};
    for (final herd in clientHerds(data)) {
      herdsByOwner.putIfAbsent(herd.ownerId, () => []).add(herd);
    }
    return [
      for (final client in data.clients)
        _summarize(client, herdsByOwner[client.rancherId] ?? const [], data),
    ];
  }

  static ClientSummary _summarize(
    VetClient client,
    List<Herd> herds,
    VetData data,
  ) {
    final herdIds = {for (final herd in herds) herd.id};
    final animals = data.animals
        .where((a) => !a.isArchived && herdIds.contains(a.herdId))
        .toList();
    final animalIds = {for (final animal in animals) animal.id};
    final events = data.events.where((e) => animalIds.contains(e.animalId));
    return ClientSummary(
      client: client,
      farmNames: [for (final herd in herds) herd.name],
      animalCount: animals.length,
      speciesCount: {for (final animal in animals) animal.species.toLowerCase()}
          .length,
      attentionCount: animals
          .where((a) => a.healthStatus.needsAttention)
          .length,
      recordCount: events.length,
      followUpCount: events.where((e) => e.hasFollowUp).length,
    );
  }

  /// Totals over all the clients, or over [selectedClientId] when it is one of the accepted ones.
  static VetDashboard dashboard(VetData data, {int? selectedClientId}) {
    final accepted = acceptedRancherIds(data.clients);
    final selected = accepted.contains(selectedClientId)
        ? selectedClientId
        : null;
    final patients = VetScope.patients(data, clientId: selected);
    final animalIds = {for (final patient in patients) patient.animal.id};
    final names = {
      for (final patient in patients) patient.animal.id: patient.animal.name,
    };
    final events =
        data.events.where((e) => animalIds.contains(e.animalId)).toList()
          ..sort((a, b) {
            final byDate = b.date.compareTo(a.date);
            return byDate != 0 ? byDate : b.id.compareTo(a.id);
          });
    final upcoming =
        data.activities
            .where(
              (a) =>
                  a.isUpcoming(data.today) &&
                  (selected == null || a.ownerId == selected),
            )
            .toList()
          ..sort((a, b) {
            final byDate = a.date.compareTo(b.date);
            return byDate != 0 ? byDate : a.id.compareTo(b.id);
          });
    return VetDashboard(
      selectedClientId: selected,
      clientCount: selected == null ? accepted.length : 1,
      attentionCount: patients
          .where((p) => p.animal.healthStatus.needsAttention)
          .length,
      recordCount: events.length,
      followUpCount: events.where((e) => e.hasFollowUp).length,
      upcomingCount: upcoming.length,
      upcoming: upcoming.take(3).toList(),
      recent: [
        for (final event in events.take(5))
          VetRecord(event, names[event.animalId] ?? ''),
      ],
      summaries: summaries(data),
    );
  }

  /// The history of an animal the cache holds, or null when the veterinarian cannot see it. The cache
  /// holds only what they may see, so this is not limited to the accepted clients' farms.
  static PatientHistory? history(VetData data, int animalId) {
    final animal = data.animals.where((a) => a.id == animalId).firstOrNull;
    if (animal == null) return null;
    final herd = data.herds.where((h) => h.id == animal.herdId).firstOrNull;
    final ownerId = herd?.ownerId;
    final owner = data.clients.where((c) => c.rancherId == ownerId).firstOrNull;
    final events = data.events.where((e) => e.animalId == animalId).toList()
      ..sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });
    final activities =
        data.activities
            .where((a) => ownerId != null && a.ownerId == ownerId)
            .toList()
          ..sort((a, b) {
            final byDate = a.date.compareTo(b.date);
            return byDate != 0 ? byDate : a.id.compareTo(b.id);
          });
    return PatientHistory(
      patient: Patient(
        animal: animal,
        herdName: herd?.name ?? '',
        ownerId: ownerId ?? 0,
        ownerName: owner?.rancherName ?? herd?.owner ?? '',
      ),
      events: events,
      activities: activities,
    );
  }
}
