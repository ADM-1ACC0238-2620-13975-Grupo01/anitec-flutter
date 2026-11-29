import 'package:anitec_flutter/core/database/app_database.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/core/outbox/offline_create.dart';
import 'package:anitec_flutter/core/outbox/outbox.dart';
import 'package:anitec_flutter/livestock/data/livestock_mappers.dart';
import 'package:anitec_flutter/livestock/data/livestock_repository_impl.dart';
import 'package:anitec_flutter/livestock/domain/livestock.dart';
import 'package:anitec_flutter/livestock/domain/livestock_drafts.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/db.dart';
import '../support/fakes.dart';

Map<String, dynamic> animalJson({
  int id = 5,
  String name = 'Luna',
  String status = 'Saludable',
  int version = 1,
  int? corralId = 10,
}) => {
  'id': id,
  'tag': 'A-005',
  'name': name,
  'species': 'Bovino',
  'breed': 'Holstein',
  'gender': 'Hembra',
  'birthDate': null,
  'weight': 400.0,
  'status': status,
  'herdId': 1,
  'corralId': corralId,
  'version': version,
};

const draft = AnimalDraft(
  tag: 'A-005',
  name: 'Luna',
  species: 'Bovino',
  breed: 'Holstein',
  gender: 'Hembra',
  weight: 400,
  status: 'Saludable',
  herdId: 1,
  corralId: 10,
);

void main() {
  late FakeAdapter adapter;
  late AppDatabase db;
  late Dio dio;
  late LivestockRepositoryImpl repository;

  setUp(() {
    adapter = FakeAdapter({});
    db = memoryDb();
    dio = fakeDio(adapter);
    repository = LivestockRepositoryImpl(
      dio,
      db,
      () => rancherSession,
      OutboxQueue(db),
    );
  });

  Future<void> seedAnimal(Animal animal) =>
      db.into(db.animals).insert(animal.toCompanion());

  Future<List<Animal>> cachedAnimals() => repository.watchAnimals().first;

  group('create an animal', () {
    test(
      'online: posts every field with an Idempotency-Key and caches it',
      () async {
        adapter.responses['POST animals'] = (201, animalJson());

        final result = await repository.createAnimal(draft);

        expect(result, isA<Created<Animal>>());
        final request = adapter.requests.single;
        expect(request.headers['Idempotency-Key'], isA<String>());
        expect((request.body as Map).keys, draft.toJson().keys);
        expect((await cachedAnimals()).single.id, 5);
      },
    );

    test(
      'offline: queues the body and caches a local copy under a negative id',
      () async {
        adapter.offline = true;

        final result = await repository.createAnimal(draft);

        expect(result, isA<Queued<Animal>>());
        final localId = (result as Queued<Animal>).localId;
        expect(localId, lessThan(0));
        final local = (await cachedAnimals()).single;
        expect(local.id, localId);
        expect(local.name, 'Luna');
        expect(local.corralId, 10);
        final queued = await OutboxQueue(db).watchAll().first;
        expect(queued.single.kind, OutboxKinds.createAnimal);
      },
    );

    test('a rejected animal is not queued', () async {
      adapter.responses['POST animals'] = (400, {'message': 'bad'});

      await expectLater(
        repository.createAnimal(draft),
        throwsA(
          isA<AppException>().having(
            (e) => e.error,
            'error',
            isA<ValidationError>(),
          ),
        ),
      );
      expect(await OutboxQueue(db).watchAll().first, isEmpty);
      expect(await cachedAnimals(), isEmpty);
    });
  });

  group('update an animal', () {
    test(
      'sends If-Match with the base version and caches the answer',
      () async {
        await seedAnimal(animalFromJson(animalJson(version: 2)));
        adapter.responses['PUT animals/5'] = (
          200,
          animalJson(name: 'Luna II', version: 3),
        );

        final updated = await repository.updateAnimal(5, draft, 2);

        expect(updated.version, 3);
        final request = adapter.requests.single;
        expect(request.method, 'PUT');
        expect(request.headers['If-Match'], '"2"');
        expect((request.body as Map)['name'], 'Luna');
        final cached = (await cachedAnimals()).single;
        expect(cached.name, 'Luna II');
        expect(cached.version, 3);
      },
    );

    test('a 412 caches the server copy and explains the differences', () async {
      await seedAnimal(animalFromJson(animalJson(version: 2)));
      adapter.responses['PUT animals/5'] = (
        412,
        {
          'message': 'changed',
          'currentVersion': 4,
          'current': animalJson(name: 'Server name', version: 4),
        },
      );

      Object? caught;
      try {
        await repository.updateAnimal(5, draft, 2);
      } on AppException catch (e) {
        caught = e.error;
      }

      expect(caught, isA<OutOfDateError>());
      final error = caught! as OutOfDateError;
      expect(error.currentVersion, 4);
      expect(error.differences.map((d) => d.key), contains('name'));
      final cached = (await cachedAnimals()).single;
      expect(cached.name, 'Server name');
      expect(cached.version, 4);
    });

    test('without a connection it fails with NetworkError', () async {
      adapter.offline = true;
      await expectLater(
        repository.updateAnimal(5, draft, 2),
        throwsA(
          isA<AppException>().having(
            (e) => e.error,
            'error',
            isA<NetworkError>(),
          ),
        ),
      );
    });
  });

  group('delete and change status', () {
    test(
      'delete sends If-Match and removes the animal and its records',
      () async {
        await seedAnimal(animalFromJson(animalJson(version: 3)));
        adapter.responses['DELETE animals/5'] = (204, null);

        await repository.deleteAnimal(5, 3);

        expect(adapter.requests.single.headers['If-Match'], '"3"');
        expect(await cachedAnimals(), isEmpty);
      },
    );

    test('single status change patches with If-Match', () async {
      await seedAnimal(animalFromJson(animalJson()));
      adapter.responses['PATCH animals/5/status'] = (
        200,
        animalJson(status: 'Archivado', version: 2),
      );

      final updated = await repository.updateAnimalStatus(5, 'Archivado', 1);

      expect(updated.isArchived, isTrue);
      final request = adapter.requests.single;
      expect(request.headers['If-Match'], '"1"');
      expect(request.body, {'status': 'Archivado'});
      expect((await cachedAnimals()).single.status, 'Archivado');
    });

    test('bulk status change patches the ids and caches the answers', () async {
      await seedAnimal(animalFromJson(animalJson(id: 5)));
      await seedAnimal(animalFromJson(animalJson(id: 6, name: 'Mora')));
      adapter.responses['PATCH animals/bulk-status'] = (
        200,
        [
          animalJson(id: 5, status: 'Vendido'),
          animalJson(id: 6, status: 'Vendido'),
        ],
      );

      await repository.updateAnimalsStatus([5, 6], 'Vendido');

      expect(adapter.requests.single.body, {
        'animalIds': [5, 6],
        'status': 'Vendido',
      });
      expect((await cachedAnimals()).map((a) => a.status), [
        'Vendido',
        'Vendido',
      ]);
    });

    test('bulk delete sends the ids in the body', () async {
      await seedAnimal(animalFromJson(animalJson(id: 5)));
      await seedAnimal(animalFromJson(animalJson(id: 6, name: 'Mora')));
      adapter.responses['DELETE animals/bulk'] = (204, null);

      await repository.deleteAnimals([5]);

      expect(adapter.requests.single.body, {
        'animalIds': [5],
      });
      expect((await cachedAnimals()).single.id, 6);
    });
  });

  group('batch and photo', () {
    test('a batch posts every field and caches the created animals', () async {
      adapter.responses['POST animals/bulk'] = (
        201,
        [
          animalJson(id: 11, name: 'pollo-001'),
          animalJson(id: 12, name: 'pollo-002'),
        ],
      );

      final created = await repository.createAnimalBatch(
        const AnimalBatchDraft(
          species: 'Pollo',
          breed: 'Cobb',
          gender: 'Mixto',
          weight: 1.5,
          status: 'Saludable',
          herdId: 1,
          corralId: 10,
          quantity: 2,
          name: 'pollo',
        ),
      );

      expect(created, hasLength(2));
      final body = adapter.requests.single.body as Map;
      expect(body['quantity'], 2);
      expect(body['name'], 'pollo');
      expect(body.containsKey('birthDate'), isTrue);
      expect(await cachedAnimals(), hasLength(2));
    });

    test('the photo goes as multipart to animals/upload-image', () async {
      adapter.responses['POST animals/upload-image'] = (
        200,
        {'url': '/uploads/animals/x.jpg'},
      );

      final url = await repository.uploadAnimalImage([1, 2, 3]);

      expect(url, '/uploads/animals/x.jpg');
      final body = adapter.requests.single.body;
      expect(body, isA<FormData>());
      expect((body! as FormData).files.single.key, 'file');
    });
  });

  group('farms and corrals', () {
    test('create, update and delete a farm', () async {
      const herdDraft = HerdDraft(
        name: 'Los Pinos',
        location: 'Cusco',
        owner: 'Ana',
        ownerId: 7,
        mainType: 'Bovino',
      );
      adapter.responses['POST herds'] = (201, {...herdDraft.toJson(), 'id': 1});
      await repository.createHerd(herdDraft);
      expect((await repository.watchHerds().first).single.name, 'Los Pinos');

      adapter.responses['PUT herds/1'] = (
        200,
        {...herdDraft.toJson(), 'id': 1, 'name': 'Los Pinos II'},
      );
      await repository.updateHerd(1, herdDraft);
      expect((await repository.watchHerds().first).single.name, 'Los Pinos II');
      expect((adapter.requests.last.body as Map).keys, herdDraft.toJson().keys);

      adapter.responses['DELETE herds/1'] = (204, null);
      await repository.deleteHerd(1);
      expect(await repository.watchHerds().first, isEmpty);
    });

    test('deleting a corral leaves its animals without a corral', () async {
      adapter.responses['POST corrals'] = (
        201,
        {'id': 10, 'name': 'Norte', 'herdId': 1},
      );
      await repository.createCorral(
        const CorralDraft(name: 'Norte', herdId: 1),
      );
      await seedAnimal(animalFromJson(animalJson(corralId: 10)));
      adapter.responses['DELETE corrals/10'] = (204, null);

      await repository.deleteCorral(10);

      expect(await repository.watchCorrals().first, isEmpty);
      expect((await cachedAnimals()).single.corralId, isNull);
    });

    test('update a corral', () async {
      adapter.responses['PUT corrals/10'] = (
        200,
        {'id': 10, 'name': 'Sur', 'herdId': 1},
      );
      await repository.updateCorral(
        10,
        const CorralDraft(name: 'Sur', herdId: 1),
      );
      expect((await repository.watchCorrals().first).single.name, 'Sur');
      expect(adapter.requests.single.body, {'name': 'Sur', 'herdId': 1});
    });
  });
}
