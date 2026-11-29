import 'package:anitec_flutter/veterinary/domain/vet_client.dart';
import 'package:anitec_flutter/veterinary/domain/vet_scope.dart';
import 'package:flutter_test/flutter_test.dart';

import 'vet_fixtures.dart';

void main() {
  group('patients', () {
    test('are the active animals of the clients who accepted, only', () {
      final patients = VetScope.patients(vetData);

      expect(patients.map((p) => p.animal.name), ['Luna', 'Mora', 'Tita']);
      // Not Beto's (pending), not Dora's (the farm only names the veterinarian), not the archived one.
      expect(patients.map((p) => p.ownerName).toSet(), {'Ana Pérez'});
      expect(patients.first.herdName, 'Los Pinos');
    });

    test('are narrowed by client, farm and search', () {
      expect(VetScope.patients(vetData, clientId: 8), isEmpty);
      expect(
        VetScope.patients(
          vetData,
          clientId: 7,
          herdId: 2,
        ).map((p) => p.animal.id),
        [3],
      );
      expect(
        VetScope.patients(vetData, query: 'holst').map((p) => p.animal.id),
        [1],
      );
      expect(
        VetScope.patients(vetData, query: ' t-002 ').map((p) => p.animal.id),
        [2],
      );
      expect(VetScope.patients(vetData, query: 'zzz'), isEmpty);
    });

    test('disappear when the access is revoked and appear when accepted', () {
      VetData withStatus(String status) => VetData(
        clients: [
          VetClient(rancherId: 7, rancherName: 'Ana Pérez', status: status),
        ],
        herds: vetData.herds,
        animals: vetData.animals,
        events: vetData.events,
        activities: vetData.activities,
        today: vetData.today,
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
      final ana = VetScope.summaries(vetData).first;

      expect(ana.client.rancherName, 'Ana Pérez');
      expect(ana.farmNames, ['Los Pinos', 'El Roble']);
      expect(ana.animalCount, 3);
      expect(ana.speciesCount, 2);
      expect(ana.attentionCount, 2);
      expect(ana.recordCount, 3);
      expect(ana.followUpCount, 1);
    });

    test('have no figures before the rancher accepts, or after revoking', () {
      final summaries = VetScope.summaries(vetData);

      for (final summary in summaries.skip(1)) {
        expect(summary.farmNames, isEmpty, reason: summary.client.rancherName);
        expect(summary.animalCount, 0);
        expect(summary.recordCount, 0);
      }
    });
  });

  group('dashboard', () {
    test('adds up all the clients', () {
      final dashboard = VetScope.dashboard(vetData);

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
      final dashboard = VetScope.dashboard(vetData);

      // Completed and past ones do not count.
      expect(dashboard.upcomingCount, 2);
      expect(dashboard.upcoming.map((a) => a.title), ['De Dora', 'Vacunar']);
    });

    test('narrows to one accepted client and ignores anybody else', () {
      expect(VetScope.dashboard(vetData, selectedClientId: 7).clientCount, 1);
      final ana = VetScope.dashboard(vetData, selectedClientId: 7);
      expect(ana.selectedClientId, 7);
      expect(ana.upcoming.map((a) => a.title), ['Vacunar']);

      // A pending client or an unknown one falls back to "all clients".
      expect(
        VetScope.dashboard(vetData, selectedClientId: 8).selectedClientId,
        isNull,
      );
      expect(
        VetScope.dashboard(vetData, selectedClientId: 123).selectedClientId,
        isNull,
      );
    });
  });

  group('history', () {
    test('lists the records of the animal, newest first, with the owner', () {
      final history = VetScope.history(vetData, 1)!;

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
      expect(VetScope.history(vetData, 999), isNull);
    });

    test('still opens an archived animal (the scanner can find it)', () {
      expect(VetScope.history(vetData, 4)!.events.map((e) => e.id), [5]);
    });
  });
}
