import 'package:anitec_flutter/activities/domain/activity.dart';
import 'package:anitec_flutter/livestock/domain/livestock.dart';
import 'package:anitec_flutter/sanitary/domain/health_event.dart';
import 'package:anitec_flutter/veterinary/domain/vet_client.dart';
import 'package:anitec_flutter/veterinary/domain/vet_scope.dart';

/// The veterinarian (id 9) has Ana (7) as accepted client, Beto (8) pending and Carla (6) revoked.
/// The cache also holds a farm of Dora (50) that only names the veterinarian.
final vetData = VetData(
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
