import 'package:anitec_flutter/activities/domain/activity.dart';
import 'package:anitec_flutter/livestock/domain/livestock.dart';
import 'package:anitec_flutter/sanitary/domain/health_event.dart';
import 'package:anitec_flutter/veterinary/domain/vet_client.dart';
import 'package:anitec_flutter/veterinary/domain/vet_scope.dart';
import 'package:flutter_test/flutter_test.dart';

/// The veterinarian (id 9) has Ana (7) as accepted client, Beto (8) pending and Carla (6) revoked.
/// The cache also holds a farm of Dora (50) that only names the veterinarian.
final _data = VetData(
  clients: const [
    VetClient(
      rancherId: 7,
      rancherName: 'Ana Pérez',
      status: 'Accepted',
      herds: 2,
      animals: 3,
    ),
    VetClient(rancherId: 8, rancherName: 'Beto', status: 'Pending'),
    VetClient(rancherId: 6, rancherName: 'Carla', status: 'Revoked'),
  ],
  herds: const [
    Herd(id: 1, name: 'Los Pinos', ownerId: 7),
    Herd(id: 2, name: 'El Roble', ownerId: 7),
    Herd(id: 3, name: 'De Beto', ownerId: 8),
    Herd(id: 4, name: 'De Dora', ownerId: 50, veterinarianId: 9),
  ],
  animals: const [
    Animal(
      id: 1,
      name: 'Luna',
      tag: 'T-001',
      species: 'Bovino',
      breed: 'Holstein',
      status: 'Observacion',
      herdId: 1,
    ),
    Animal(
      id: 2,
      name: 'Mora',
      tag: 'T-002',
      species: 'Bovino',
      breed: 'Jersey',
      status: 'Saludable',
      herdId: 1,
    ),
    Animal(
      id: 3,
      name: 'Tita',
      species: 'Ovino',
      status: 'En tratamiento',
      herdId: 2,
    ),
    Animal(id: 4, name: 'Vieja', status: 'Archivado', herdId: 2),
    Animal(id: 5, name: 'DeBeto', status: 'Saludable', herdId: 3),
    Animal(id: 6, name: 'DeDora', status: 'Saludable', herdId: 4),
  ],
  events: const [
    HealthEvent(
      id: 1,
      animalId: 1,
      type: HealthTypes.incident,
      date: '2026-10-01',
      nextDueDate: '2026-10-30',
    ),
    HealthEvent(
      id: 2,
      animalId: 3,
      type: HealthTypes.vaccine,
      date: '2026-10-10',
    ),
    HealthEvent(
      id: 3,
      animalId: 2,
      type: HealthTypes.checkup,
      date: '2026-10-10',
    ),
    HealthEvent(
      id: 4,
      animalId: 6,
      type: HealthTypes.checkup,
      date: '2026-10-20',
    ),
    HealthEvent(
      id: 5,
      animalId: 4,
      type: HealthTypes.checkup,
      date: '2026-10-21',
    ),
  ],
  activities: const [
    Activity(
      id: 1,
      ownerId: 7,
      title: 'Vacunar',
      type: ActivityTypes.health,
      date: '2026-10-25',
      priority: ActivityPriorities.high,
      status: ActivityStatuses.scheduled,
    ),
    Activity(
      id: 2,
      ownerId: 7,
      title: 'Hecha',
      type: ActivityTypes.health,
      date: '2026-10-26',
      priority: ActivityPriorities.low,
      status: ActivityStatuses.completed,
    ),
    Activity(
      id: 3,
      ownerId: 50,
      title: 'De Dora',
      type: ActivityTypes.vetVisit,
      date: '2026-10-24',
      priority: ActivityPriorities.medium,
      status: ActivityStatuses.pending,
      veterinarianId: 9,
    ),
    Activity(
      id: 4,
      ownerId: 7,
      title: 'Pasada',
      type: ActivityTypes.health,
      date: '2026-10-01',
      priority: ActivityPriorities.low,
      status: ActivityStatuses.pending,
    ),
  ],
  today: DateTime(2026, 10, 23),
);

void main() {
  group('patients', () {
    test('are the active animals of the clients who accepted, only', () {
      final patients = VetScope.patients(_data);

      expect(patients.map((p) => p.animal.name), ['Luna', 'Mora', 'Tita']);
      // Not Beto's (pending), not Dora's (the farm only names the veterinarian), not the archived one.
      expect(patients.map((p) => p.ownerName).toSet(), {'Ana Pérez'});
      expect(patients.first.herdName, 'Los Pinos');
    });

    test('are narrowed by client, farm and search', () {
      expect(VetScope.patients(_data, clientId: 8), isEmpty);
      expect(
        VetScope.patients(
          _data,
          clientId: 7,
          herdId: 2,
        ).map((p) => p.animal.id),
        [3],
      );
      expect(VetScope.patients(_data, query: 'holst').map((p) => p.animal.id), [
        1,
      ]);
      expect(
        VetScope.patients(_data, query: ' t-002 ').map((p) => p.animal.id),
        [2],
      );
      expect(VetScope.patients(_data, query: 'zzz'), isEmpty);
    });

    test('disappear when the access is revoked and appear when accepted', () {
      VetData withStatus(String status) => VetData(
        clients: [
          VetClient(rancherId: 7, rancherName: 'Ana Pérez', status: status),
        ],
        herds: _data.herds,
        animals: _data.animals,
        events: _data.events,
        activities: _data.activities,
        today: _data.today,
      );

      expect(
        VetScope.patients(withStatus(ClientStatuses.accepted)),
        hasLength(3),
      );
      expect(VetScope.patients(withStatus(ClientStatuses.revoked)), isEmpty);
      expect(VetScope.patients(withStatus(ClientStatuses.pending)), isEmpty);
      expect(VetScope.patients(withStatus('accepted')), hasLength(3));
    });
  });

  group('client summaries', () {
    test('count the animals and records of an accepted client', () {
      final ana = VetScope.summaries(_data).first;

      expect(ana.client.rancherName, 'Ana Pérez');
      expect(ana.farmNames, ['Los Pinos', 'El Roble']);
      expect(ana.animalCount, 3);
      expect(ana.speciesCount, 2);
      expect(ana.attentionCount, 2);
      expect(ana.recordCount, 3);
      expect(ana.followUpCount, 1);
    });

    test('have no figures before the rancher accepts, or after revoking', () {
      final summaries = VetScope.summaries(_data);

      for (final summary in summaries.skip(1)) {
        expect(summary.farmNames, isEmpty, reason: summary.client.rancherName);
        expect(summary.animalCount, 0);
        expect(summary.recordCount, 0);
      }
    });
  });

  group('dashboard', () {
    test('adds up all the clients', () {
      final dashboard = VetScope.dashboard(_data);

      expect(dashboard.clientCount, 1);
      expect(dashboard.attentionCount, 2);
      expect(dashboard.recordCount, 3);
      expect(dashboard.followUpCount, 1);
      expect(dashboard.recent.map((r) => r.event.id), [3, 2, 1]);
      expect(dashboard.recent.map((r) => r.animalName), [
        'Mora',
        'Tita',
        'Luna',
      ]);
      expect(dashboard.summaries, hasLength(3));
    });

    test('counts the upcoming activities, soonest first', () {
      final dashboard = VetScope.dashboard(_data);

      // Completed and past ones do not count.
      expect(dashboard.upcomingCount, 2);
      expect(dashboard.upcoming.map((a) => a.title), ['De Dora', 'Vacunar']);
    });

    test('narrows to one accepted client and ignores anybody else', () {
      expect(VetScope.dashboard(_data, selectedClientId: 7).clientCount, 1);
      final ana = VetScope.dashboard(_data, selectedClientId: 7);
      expect(ana.selectedClientId, 7);
      expect(ana.upcoming.map((a) => a.title), ['Vacunar']);

      // A pending client or an unknown one falls back to "all clients".
      expect(
        VetScope.dashboard(_data, selectedClientId: 8).selectedClientId,
        isNull,
      );
      expect(
        VetScope.dashboard(_data, selectedClientId: 123).selectedClientId,
        isNull,
      );
    });
  });

  group('history', () {
    test('lists the records of the animal, newest first, with the owner', () {
      final history = VetScope.history(_data, 1)!;

      expect(history.patient.animal.name, 'Luna');
      expect(history.patient.ownerName, 'Ana Pérez');
      expect(history.patient.herdName, 'Los Pinos');
      expect(history.events.map((e) => e.id), [1]);
      // Activities about the owner, soonest first; the ones of other ranchers stay out.
      expect(history.activities.map((a) => a.title), [
        'Pasada',
        'Vacunar',
        'Hecha',
      ]);
    });

    test('is null for an animal that is not in the cache', () {
      expect(VetScope.history(_data, 999), isNull);
    });

    test('still opens an archived animal (the scanner can find it)', () {
      expect(VetScope.history(_data, 4)!.events.map((e) => e.id), [5]);
    });
  });
}
