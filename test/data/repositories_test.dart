import 'package:anitec_flutter/activities/data/activities_repository_impl.dart';
import 'package:anitec_flutter/core/database/app_database.dart';
import 'package:anitec_flutter/core/network/api_client.dart';
import 'package:anitec_flutter/livestock/data/livestock_mappers.dart';
import 'package:anitec_flutter/livestock/domain/livestock.dart';
import 'package:drift/native.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/core/session/user_session.dart';
import 'package:anitec_flutter/iam/data/auth_repository_impl.dart';
import 'package:anitec_flutter/livestock/data/livestock_repository_impl.dart';
import 'package:anitec_flutter/sanitary/data/sanitary_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  late FakeAdapter adapter;
  late Dio dio;
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    adapter = FakeAdapter({});
    dio = createApiClient(
      baseUrl: 'http://localhost/api/v1/',
      readToken: () => 'token',
      onUnauthorized: () {},
      adapter: adapter,
    );
  });

  test(
    'livestock refresh stores the herds, corrals and animals of the rancher',
    () async {
      adapter.responses['GET herds'] = (
        200,
        [
          {
            'id': 1,
            'name': 'Los Pinos',
            'location': 'Cusco',
            'owner': 'Ana',
            'ownerId': 7,
            'veterinarianId': null,
            'mainType': 'Bovino',
          },
          {'id': 2, 'name': 'Ajena', 'ownerId': 99},
        ],
      );
      adapter.responses['GET corrals'] = (
        200,
        [
          {'id': 1, 'name': 'Corral 1', 'herdId': 1},
          {'id': 2, 'name': 'Ajeno', 'herdId': 2},
        ],
      );
      adapter.responses['GET animals'] = (
        200,
        [
          {
            'id': 5,
            'tag': 'A-005',
            'name': 'Luna',
            'species': 'Bovino',
            'breed': 'Holstein',
            'gender': 'Hembra',
            'birthDate': null,
            'weight': 410.5,
            'status': 'Observacion',
            'herdId': 1,
            'corralId': 1,
            'version': 3,
          },
          {'id': 6, 'name': 'Otra', 'status': 'Saludable', 'herdId': 2},
        ],
      );
      final repository = LivestockRepositoryImpl(dio, db, () => rancherSession);

      await repository.refresh();

      final herds = await repository.watchHerds().first;
      final corrals = await repository.watchCorrals().first;
      final animals = await repository.watchAnimals().first;
      expect(herds.single.name, 'Los Pinos');
      expect(herds.single.ownerId, 7);
      expect(corrals.single.name, 'Corral 1');
      expect(animals.single.name, 'Luna');
      expect(animals.single.tag, 'A-005');
      expect(animals.single.weight, 410.5);
      expect(animals.single.corralId, 1);
      expect(animals.single.version, 3);
      expect(animals.single.healthStatus.needsAttention, isTrue);
    },
  );

  test('livestock refresh keeps the animals created offline', () async {
    adapter.responses['GET herds'] = (
      200,
      [
        {'id': 1, 'name': 'Los Pinos', 'ownerId': 7},
      ],
    );
    adapter.responses['GET corrals'] = (200, []);
    adapter.responses['GET animals'] = (
      200,
      [
        {'id': 5, 'name': 'Luna', 'status': 'Saludable', 'herdId': 1},
      ],
    );
    await db
        .into(db.animals)
        .insert(
          const Animal(
            id: -1,
            name: 'Offline',
            status: 'Saludable',
            herdId: 1,
          ).toCompanion(),
        );
    final repository = LivestockRepositoryImpl(dio, db, () => rancherSession);

    await repository.refresh();

    final animals = await repository.watchAnimals().first;
    expect(animals.map((a) => a.id), unorderedEquals([-1, 5]));
  });

  test(
    'sanitary refresh keeps the events of the animals the user sees',
    () async {
      await db
          .into(db.animals)
          .insert(
            const Animal(
              id: 5,
              name: 'Luna',
              status: 'Saludable',
              herdId: 1,
            ).toCompanion(),
          );
      adapter.responses['GET health-events'] = (
        200,
        [
          {'id': 1, 'animalId': 5, 'type': 'Vacuna', 'date': '2026-10-10'},
          {
            'id': 2,
            'animalId': 5,
            'type': 'Incidencia',
            'date': '2026-10-11',
            'description': 'Cojera',
            'nextDueDate': '2026-10-20',
            'version': 2,
          },
          {'id': 3, 'animalId': 99, 'type': 'Vacuna', 'date': '2026-10-12'},
        ],
      );
      final repository = SanitaryRepositoryImpl(dio, db);

      await repository.refresh();

      final events = await repository.watchEvents().first;
      expect(events.map((e) => e.id), unorderedEquals([1, 2]));
      final cojera = events.firstWhere((e) => e.id == 2);
      expect(cojera.description, 'Cojera');
      expect(cojera.hasFollowUp, isTrue);
      expect(cojera.version, 2);
      expect(events.firstWhere((e) => e.id == 1).hasFollowUp, isFalse);
    },
  );

  test('activities come from the farm-events route and are scoped', () async {
    adapter.responses['GET farm-events'] = (
      200,
      [
        {
          'id': 3,
          'ownerId': 7,
          'veterinarianId': null,
          'title': 'Vaccination',
          'type': 'Sanitario',
          'date': '2026-10-25',
          'priority': 'Alta',
          'status': 'Pendiente',
        },
        {'id': 4, 'title': 'No owner', 'date': '2026-10-26'},
      ],
    );
    final repository = ActivitiesRepositoryImpl(dio, db, () => rancherSession);

    await repository.refresh();

    final activities = await repository.watchActivities().first;
    expect(activities.single.ownerId, 7);
    expect(activities.single.priority, 'Alta');
    expect(adapter.requests.single.path, 'farm-events');
  });

  test(
    'a failing request is an AppException and leaves the cache alone',
    () async {
      adapter.responses['GET herds'] = (500, null);
      await db
          .into(db.herds)
          .insert(const Herd(id: 1, name: 'Cached', ownerId: 7).toCompanion());
      final repository = LivestockRepositoryImpl(dio, db, () => rancherSession);

      await expectLater(
        repository.refresh(),
        throwsA(
          isA<AppException>().having(
            (e) => e.error,
            'error',
            isA<ServerError>(),
          ),
        ),
      );
      expect((await repository.watchHerds().first).single.name, 'Cached');
    },
  );

  group('sign-up', () {
    test('sends the account without an email when none is given', () async {
      adapter.responses['POST authentication/sign-up'] = (
        201,
        {'message': 'ok'},
      );

      await AuthRepositoryImpl(dio).signUp(
        username: 'ana',
        password: 'secret',
        fullName: 'Ana Pérez',
        role: UserRole.rancher,
      );

      expect(adapter.requests.single.body, {
        'username': 'ana',
        'password': 'secret',
        'fullName': 'Ana Pérez',
        'role': 'Rancher',
      });
    });

    test(
      'sends the role as the API names it and the email when given',
      () async {
        adapter.responses['POST authentication/sign-up'] = (
          201,
          {'message': 'ok'},
        );

        await AuthRepositoryImpl(dio).signUp(
          username: 'vera',
          password: 'secret',
          fullName: 'Vera Vet',
          role: UserRole.veterinarian,
          email: 'vera@example.com',
        );

        final body = adapter.requests.single.body as Map;
        expect(body['role'], 'Veterinarian');
        expect(body['email'], 'vera@example.com');
      },
    );

    for (final (message, expected) in [
      ('Email already registered', isA<EmailTakenError>()),
      ('El correo ya existe', isA<EmailTakenError>()),
      ('Username already exists', isA<UsernameTakenError>()),
    ]) {
      test('a 409 saying "$message" tells which field is taken', () async {
        adapter.responses['POST authentication/sign-up'] = (
          409,
          {'message': message},
        );

        await expectLater(
          AuthRepositoryImpl(dio).signUp(
            username: 'ana',
            password: 'secret',
            fullName: 'Ana',
            role: UserRole.rancher,
          ),
          throwsA(
            isA<AppException>().having((e) => e.error, 'error', expected),
          ),
        );
      });
    }

    test('other failures keep their kind', () async {
      adapter.responses['POST authentication/sign-up'] = (500, null);

      await expectLater(
        AuthRepositoryImpl(dio).signUp(
          username: 'ana',
          password: 'secret',
          fullName: 'Ana',
          role: UserRole.rancher,
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.error,
            'error',
            isA<ServerError>(),
          ),
        ),
      );
    });
  });

  group('sign-in', () {
    test('returns the session of the API user', () async {
      adapter.responses['POST authentication/sign-in'] = (
        200,
        {
          'id': 7,
          'username': 'ana',
          'fullName': 'Ana Pérez',
          'role': 'Rancher',
          'token': 'jwt',
          'email': 'ana@example.com',
        },
      );

      final session = await AuthRepositoryImpl(dio).signIn('ana', 'secret');

      expect(session.userId, 7);
      expect(session.fullName, 'Ana Pérez');
      expect(session.role, UserRole.rancher);
      expect(session.token, 'jwt');
      expect(session.email, 'ana@example.com');
    });

    test('uses the username when the full name is blank', () async {
      adapter.responses['POST authentication/sign-in'] = (
        200,
        {
          'id': 7,
          'username': 'ana',
          'fullName': '',
          'role': 'rancher',
          'token': 'jwt',
        },
      );
      final session = await AuthRepositoryImpl(dio).signIn('ana', 'secret');
      expect(session.fullName, 'ana');
      expect(session.role, UserRole.rancher);
    });

    test('an unknown role is rejected', () async {
      adapter.responses['POST authentication/sign-in'] = (
        200,
        {'id': 7, 'username': 'x', 'role': 'Admin', 'token': 'jwt'},
      );
      await expectLater(
        AuthRepositoryImpl(dio).signIn('x', 'y'),
        throwsA(
          isA<AppException>().having(
            (e) => e.error,
            'error',
            isA<UnknownError>(),
          ),
        ),
      );
    });

    test('wrong credentials (400) are a ValidationError', () async {
      adapter.responses['POST authentication/sign-in'] = (
        400,
        {'message': 'bad'},
      );
      await expectLater(
        AuthRepositoryImpl(dio).signIn('ana', 'wrong'),
        throwsA(
          isA<AppException>().having(
            (e) => e.error,
            'error',
            isA<ValidationError>(),
          ),
        ),
      );
    });
  });
}
