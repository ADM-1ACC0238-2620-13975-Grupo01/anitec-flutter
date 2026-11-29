import 'package:anitec_flutter/livestock/domain/animal_options.dart';
import 'package:anitec_flutter/livestock/domain/animal_policies.dart';
import 'package:anitec_flutter/livestock/domain/animal_search.dart';
import 'package:anitec_flutter/livestock/domain/animal_status.dart';
import 'package:anitec_flutter/livestock/domain/batch_naming.dart';
import 'package:anitec_flutter/livestock/domain/livestock.dart';
import 'package:anitec_flutter/livestock/domain/livestock_drafts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const herds = [
    Herd(id: 1, name: 'Los Pinos', ownerId: 7),
    Herd(id: 2, name: 'El Roble', ownerId: 7),
  ];
  const corrals = [
    Corral(id: 10, name: 'Norte', herdId: 1),
    Corral(id: 20, name: 'Sur', herdId: 2),
  ];
  const animals = [
    Animal(
      id: 1,
      tag: 'A-001',
      name: 'Luna',
      species: 'Bovino',
      breed: 'Holstein',
      gender: 'Hembra',
      status: 'Observacion',
      herdId: 1,
      corralId: 10,
      weight: 410.5,
      birthDate: '2024-03-01',
    ),
    Animal(
      id: 2,
      tag: 'B-002',
      name: 'Mora',
      species: 'Ovino',
      status: 'Saludable',
      herdId: 2,
      corralId: 20,
    ),
    Animal(
      id: 3,
      tag: 'C-003',
      name: 'Tita',
      species: 'Bovino',
      status: 'Archivado',
      herdId: 1,
    ),
  ];
  final views = viewsOf(animals, herds, corrals);

  List<int> ids(AnimalFilters filters) => [
    for (final v in filterAnimals(views, filters)) v.animal.id,
  ];

  group('viewsOf', () {
    test('joins the farm and corral names', () {
      expect(views[0].herdName, 'Los Pinos');
      expect(views[0].corralName, 'Norte');
      expect(views[2].corralName, isNull);
    });
  });

  group('filterAnimals', () {
    test('no filter keeps everything', () {
      expect(ids(const AnimalFilters()), [1, 2, 3]);
    });

    test('the text matches any field, ignoring case and spaces around it', () {
      expect(ids(const AnimalFilters(query: ' luna ')), [1]);
      expect(ids(const AnimalFilters(query: 'holstein')), [1]);
      expect(ids(const AnimalFilters(query: 'el roble')), [2]);
      expect(ids(const AnimalFilters(query: 'sur')), [2]);
      expect(ids(const AnimalFilters(query: '2024-03')), [1]);
      expect(ids(const AnimalFilters(query: '410.5')), [1]);
      expect(ids(const AnimalFilters(query: 'zzz')), isEmpty);
    });

    test('farm, corral, species and status must match exactly', () {
      expect(ids(const AnimalFilters(herdId: 1)), [1, 3]);
      expect(ids(const AnimalFilters(corralId: 20)), [2]);
      expect(ids(const AnimalFilters(species: 'bovino')), [1, 3]);
      expect(ids(const AnimalFilters(status: AnimalStatus.observation)), [1]);
    });

    test('filters combine', () {
      expect(
        ids(const AnimalFilters(herdId: 1, species: 'Bovino', query: 'tita')),
        [3],
      );
      expect(ids(const AnimalFilters(herdId: 2, species: 'Bovino')), isEmpty);
    });

    test('knows when a choice filter is on', () {
      expect(const AnimalFilters(query: 'x').hasChoiceFilters, isFalse);
      expect(const AnimalFilters(herdId: 1).hasChoiceFilters, isTrue);
      final cleared = const AnimalFilters(herdId: 1).copyWith(clearHerd: true);
      expect(cleared.hasChoiceFilters, isFalse);
    });
  });

  group('BatchNaming', () {
    test('numbers with three digits', () {
      expect(BatchNaming.nameFor('polloComercio', 7), 'polloComercio-007');
      expect(BatchNaming.nameFor(' pollo ', 120), 'pollo-120');
    });
  });

  group('AnimalPlacementPolicy', () {
    test('the corral must belong to the farm', () {
      expect(AnimalPlacementPolicy.isValidPlacement(1, 10, corrals), isTrue);
      expect(AnimalPlacementPolicy.isValidPlacement(1, 20, corrals), isFalse);
      expect(AnimalPlacementPolicy.isValidPlacement(1, null, corrals), isFalse);
      expect(AnimalPlacementPolicy.isValidPlacement(1, 99, corrals), isFalse);
    });

    test('a batch has between 1 and 500 animals', () {
      expect(AnimalPlacementPolicy.isValidBatchSize(0), isFalse);
      expect(AnimalPlacementPolicy.isValidBatchSize(1), isTrue);
      expect(AnimalPlacementPolicy.isValidBatchSize(500), isTrue);
      expect(AnimalPlacementPolicy.isValidBatchSize(501), isFalse);
    });
  });

  group('AnimalStatus.selectable', () {
    test('offers the four statuses of the web, never archived', () {
      expect(AnimalStatus.selectable, [
        AnimalStatus.healthy,
        AnimalStatus.observation,
        AnimalStatus.inTreatment,
        AnimalStatus.sold,
      ]);
    });
  });

  group('LivestockOptions.withCurrent', () {
    test('keeps an unknown stored value selectable', () {
      expect(
        LivestockOptions.withCurrent(LivestockOptions.gender, 'Otro valor'),
        [...LivestockOptions.gender, 'Otro valor'],
      );
      expect(
        LivestockOptions.withCurrent(LivestockOptions.gender, 'hembra'),
        LivestockOptions.gender,
      );
      expect(
        LivestockOptions.withCurrent(LivestockOptions.gender, null),
        LivestockOptions.gender,
      );
    });
  });

  group('drafts send every field', () {
    test('animal', () {
      const draft = AnimalDraft(
        tag: 'A-1',
        name: 'Luna',
        species: 'Bovino',
        breed: 'Holstein',
        gender: 'Hembra',
        weight: 100,
        status: 'Saludable',
        herdId: 1,
      );
      expect(draft.toJson().keys, {
        'tag',
        'name',
        'species',
        'breed',
        'gender',
        'birthDate',
        'weight',
        'status',
        'herdId',
        'corralId',
        'source',
        'ageRange',
        'imageUrl',
      });
    });

    test('herd, corral and batch', () {
      expect(
        const HerdDraft(
          name: 'n',
          location: 'l',
          owner: 'o',
          ownerId: 1,
          mainType: 'Mixto',
        ).toJson().keys,
        {'name', 'location', 'owner', 'ownerId', 'veterinarianId', 'mainType'},
      );
      expect(const CorralDraft(name: 'n', herdId: 1).toJson().keys, {
        'name',
        'herdId',
      });
      expect(
        const AnimalBatchDraft(
          species: 's',
          breed: 'b',
          gender: 'g',
          weight: 1,
          status: 'Saludable',
          herdId: 1,
          corralId: 2,
          quantity: 3,
        ).toJson().keys,
        {
          'species',
          'breed',
          'gender',
          'birthDate',
          'weight',
          'status',
          'herdId',
          'corralId',
          'quantity',
          'source',
          'ageRange',
          'imageUrl',
          'name',
        },
      );
    });
  });
}
