import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/core/outbox/offline_create.dart';
import 'package:anitec_flutter/core/outbox/outbox.dart';
import 'package:anitec_flutter/livestock/data/animal_photo_picker.dart';
import 'package:anitec_flutter/livestock/data/livestock_mappers.dart';
import 'package:anitec_flutter/livestock/data/livestock_repository_impl.dart';
import 'package:anitec_flutter/livestock/domain/livestock.dart';
import 'package:anitec_flutter/livestock/domain/livestock_drafts.dart';
import 'package:anitec_flutter/livestock/livestock_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../support/db.dart';
import '../support/fakes.dart';
import 'pump_routes.dart';

const _corrals = [
  Corral(id: 10, name: 'Norte', herdId: 1),
  Corral(id: 11, name: 'Centro', herdId: 1),
  Corral(id: 20, name: 'Sur', herdId: 2),
];

const _luna = Animal(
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
  version: 3,
);

void main() {
  late StubRepos repos;

  setUpAll(() {
    registerFallbackValue(
      const AnimalDraft(
        tag: '',
        name: '',
        species: '',
        breed: '',
        gender: '',
        weight: 0,
        status: '',
        herdId: 0,
      ),
    );
    registerFallbackValue(
      const AnimalBatchDraft(
        species: '',
        breed: '',
        gender: '',
        weight: 0,
        status: '',
        herdId: 0,
        corralId: 0,
        quantity: 1,
      ),
    );
    registerFallbackValue(<int>[]);
  });

  setUp(() {
    repos = stubRepositories();
    when(repos.livestock.watchCorrals)
        .thenAnswer((_) => Stream.value(_corrals));
    when(repos.livestock.watchAnimals).thenAnswer((_) => Stream.value([_luna]));
  });

  Future<GoRouter> openNew(
    WidgetTester tester, {
    FakePhotoPicker? picker,
  }) async {
    final router = await pumpRoutes(tester, repos: repos, picker: picker);
    await openRoute(tester, router, animalNewLocation);
    return router;
  }

  Future<void> type(WidgetTester tester, String label, String text) async {
    await tester.enterText(find.widgetWithText(TextField, label), text);
    await tester.pump();
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
  }

  Future<void> fillValid(WidgetTester tester) async {
    await type(tester, 'Code', 'A-100');
    await type(tester, 'Name', 'Nube');
    await type(tester, 'Breed', 'Jersey');
    await type(tester, 'Weight (kg)', '350');
  }

  group('register an animal', () {
    testWidgets('starts on the first farm and its first corral', (
      tester,
    ) async {
      await openNew(tester);

      expect(find.text('Register animal'), findsOneWidget);
      expect(find.text('Los Pinos'), findsOneWidget);
      expect(find.text('Norte'), findsOneWidget);
      expect(find.text('Cattle'), findsOneWidget);
      expect(find.text('Female'), findsOneWidget);
      expect(find.text('Healthy'), findsOneWidget);
    });

    testWidgets('sends every field with the Spanish values and goes back', (
      tester,
    ) async {
      AnimalDraft? sent;
      when(() => repos.livestock.createAnimal(any())).thenAnswer((call) async {
        sent = call.positionalArguments.first as AnimalDraft;
        return Created(_luna);
      });
      await openNew(tester);

      await fillValid(tester);
      await choose(tester, 'Animal type', 'Sheep');
      await choose(tester, 'Sex', 'Male');
      await choose(tester, 'Status', 'Under observation');
      await choose(tester, 'Origin', 'Donation');
      await choose(tester, 'Approximate age', 'Juvenile');
      await choose(tester, 'Corral', 'Centro');
      await tapSave(tester);

      expect(sent, isNotNull);
      expect(sent!.toJson(), {
        'tag': 'A-100',
        'name': 'Nube',
        'species': 'Ovino',
        'breed': 'Jersey',
        'gender': 'Macho',
        'birthDate': null,
        'weight': 350.0,
        'status': 'Observacion',
        'herdId': 1,
        'corralId': 11,
        'source': 'Donacion',
        'ageRange': 'Juvenil',
        'imageUrl': null,
      });
      expect(find.text('home'), findsOneWidget);
      expect(find.text('Changes saved.'), findsOneWidget);
    });

    testWidgets('a decimal comma is a valid weight', (tester) async {
      AnimalDraft? sent;
      when(() => repos.livestock.createAnimal(any())).thenAnswer((call) async {
        sent = call.positionalArguments.first as AnimalDraft;
        return Created(_luna);
      });
      await openNew(tester);

      await fillValid(tester);
      await type(tester, 'Weight (kg)', '410,5');
      await tapSave(tester);

      expect(sent!.weight, 410.5);
    });

    testWidgets('an incomplete form shows the errors and sends nothing', (
      tester,
    ) async {
      await openNew(tester);

      await tapSave(tester);

      expect(find.text('This field is required'), findsNWidgets(3));
      verifyNever(() => repos.livestock.createAnimal(any()));
      expect(find.text('Register animal'), findsOneWidget);
    });

    testWidgets('a weight that is not a number is refused', (tester) async {
      await openNew(tester);
      await fillValid(tester);
      await type(tester, 'Weight (kg)', 'heavy');

      await tapSave(tester);

      expect(find.text('Enter a valid weight'), findsOneWidget);
      verifyNever(() => repos.livestock.createAnimal(any()));
    });

    testWidgets('a farm without corrals offers to create one', (tester) async {
      when(repos.livestock.watchCorrals).thenAnswer(
        (_) => Stream.value(const [Corral(id: 20, name: 'Sur', herdId: 2)]),
      );
      await openNew(tester);

      expect(find.text('This farm has no corrals yet.'), findsOneWidget);
      await fillValid(tester);
      await tapSave(tester);
      // No corral chosen: the form asks for one.
      expect(find.text('This field is required'), findsOneWidget);

      await tester.tap(find.text('Create a corral'));
      await tester.pumpAndSettle();
      expect(find.text('New corral'), findsWidgets);
    });

    testWidgets('a queued animal says it will be sent later', (tester) async {
      when(() => repos.livestock.createAnimal(any()))
          .thenAnswer((_) async => const Queued<Animal>(-1));
      await openNew(tester);

      await fillValid(tester);
      await tapSave(tester);

      expect(
        find.text(
          'Saved on this device. It will be sent when you are back online.',
        ),
        findsOneWidget,
      );
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('a failure shows the message and keeps the form', (
      tester,
    ) async {
      when(() => repos.livestock.createAnimal(any()))
          .thenThrow(const AppException(ServerError(500)));
      await openNew(tester);

      await fillValid(tester);
      await tapSave(tester);

      expect(
        find.text('The server had a problem. Please try again later.'),
        findsOneWidget,
      );
      expect(find.text('Register animal'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Nube'), findsOneWidget);
    });
  });

  group('register offline', () {
    testWidgets('keeps the animal on the device under a negative id', (
      tester,
    ) async {
      final db = memoryDb();
      final adapter = FakeAdapter({})..offline = true;
      await db
          .into(db.herds)
          .insert(
            const Herd(id: 1, name: 'Los Pinos', ownerId: 7).toCompanion(),
          );
      await db.into(db.corrals).insert(_corrals.first.toCompanion());
      final repository = LivestockRepositoryImpl(
        fakeDio(adapter),
        db,
        () => rancherSession,
        OutboxQueue(db),
      );
      // The screens talk to the mock; it forwards to the real repository over the in-memory database.
      when(repos.livestock.watchHerds)
          .thenAnswer((_) => repository.watchHerds());
      when(repos.livestock.watchCorrals)
          .thenAnswer((_) => repository.watchCorrals());
      when(repos.livestock.watchAnimals)
          .thenAnswer((_) => repository.watchAnimals());
      when(() => repos.livestock.createAnimal(any())).thenAnswer(
        (call) => repository.createAnimal(call.positionalArguments.first),
      );
      final router = await pumpRoutes(tester, repos: repos);
      await openRoute(tester, router, animalNewLocation);

      await fillValid(tester);
      await tapSave(tester);

      final cached = await db.select(db.animals).get();
      expect(cached.single.id, lessThan(0));
      expect(cached.single.name, 'Nube');
      expect(cached.single.corralId, 10);
      final queue = await db.select(db.pendingOperations).get();
      expect(queue.single.kind, OutboxKinds.createAnimal);
      expect(
        find.text(
          'Saved on this device. It will be sent when you are back online.',
        ),
        findsOneWidget,
      );
      expect(find.text('home'), findsOneWidget);
    });
  });

  group('register a batch', () {
    testWidgets('previews the numbered names and sends one request', (
      tester,
    ) async {
      AnimalBatchDraft? sent;
      when(() => repos.livestock.createAnimalBatch(any()))
          .thenAnswer((call) async {
            sent = call.positionalArguments.first as AnimalBatchDraft;
            return [_luna, _luna];
          });
      await openNew(tester);

      await tester.tap(find.text('Several (corral)'));
      await tester.pumpAndSettle();
      // The code and name of a single animal are not asked.
      expect(find.widgetWithText(TextField, 'Code'), findsNothing);
      expect(find.text('Number of animals'), findsOneWidget);

      await type(tester, 'Base name (optional)', 'polloComercio');
      await type(tester, 'Number of animals', '10');
      expect(
        find.textContaining('polloComercio-001 … polloComercio-010'),
        findsOneWidget,
      );
      await type(tester, 'Breed', 'Cobb');
      await type(tester, 'Weight (kg)', '1,5');
      await choose(tester, 'Animal type', 'Chicken');
      await tapSave(tester);

      expect(sent!.toJson(), {
        'species': 'Pollo',
        'breed': 'Cobb',
        'gender': 'Hembra',
        'birthDate': null,
        'weight': 1.5,
        'status': 'Saludable',
        'herdId': 1,
        'corralId': 10,
        'quantity': 10,
        'source': null,
        'ageRange': null,
        'imageUrl': null,
        'name': 'polloComercio',
      });
      expect(find.text('2 animals registered.'), findsOneWidget);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('a quantity outside 1 to 500 is refused', (tester) async {
      await openNew(tester);
      await tester.tap(find.text('Several (corral)'));
      await tester.pumpAndSettle();
      await type(tester, 'Breed', 'Cobb');

      await type(tester, 'Number of animals', '501');
      await tapSave(tester);

      expect(find.text('Enter a number between 1 and 500.'), findsOneWidget);
      verifyNever(() => repos.livestock.createAnimalBatch(any()));
    });

    testWidgets('the name is optional in a batch', (tester) async {
      AnimalBatchDraft? sent;
      when(() => repos.livestock.createAnimalBatch(any()))
          .thenAnswer((call) async {
            sent = call.positionalArguments.first as AnimalBatchDraft;
            return [_luna];
          });
      await openNew(tester);
      await tester.tap(find.text('Several (corral)'));
      await tester.pumpAndSettle();
      await type(tester, 'Breed', 'Cobb');
      await type(tester, 'Number of animals', '3');

      await tapSave(tester);

      expect(sent!.name, isNull);
      expect(sent!.quantity, 3);
    });
  });

  group('photo', () {
    testWidgets('is uploaded at once and its path goes with the animal', (
      tester,
    ) async {
      final picker = FakePhotoPicker(PhotoPick.photo(onePixelPhoto));
      when(() => repos.livestock.uploadAnimalImage(any()))
          .thenAnswer((_) async => '/uploads/animals/nube.jpg');
      AnimalDraft? sent;
      when(() => repos.livestock.createAnimal(any())).thenAnswer((call) async {
        sent = call.positionalArguments.first as AnimalDraft;
        return Created(_luna);
      });
      await openNew(tester, picker: picker);

      await tester.tap(find.text('Choose from gallery'));
      await tester.pumpAndSettle();
      expect(picker.asked, [PhotoSource.gallery]);
      verify(() => repos.livestock.uploadAnimalImage(any())).called(1);
      expect(find.text('Remove photo'), findsOneWidget);

      await fillValid(tester);
      await tapSave(tester);

      expect(sent!.imageUrl, '/uploads/animals/nube.jpg');
    });

    testWidgets('the camera button asks for the camera', (tester) async {
      final picker = FakePhotoPicker(
        const PhotoPick.failed(PhotoPickFailure.cancelled),
      );
      await openNew(tester, picker: picker);

      await tester.tap(find.text('Take photo'));
      await tester.pumpAndSettle();

      expect(picker.asked, [PhotoSource.camera]);
      verifyNever(() => repos.livestock.uploadAnimalImage(any()));
    });

    testWidgets('a failed upload shows the message and drops the photo', (
      tester,
    ) async {
      final picker = FakePhotoPicker(PhotoPick.photo(onePixelPhoto));
      when(() => repos.livestock.uploadAnimalImage(any()))
          .thenThrow(const AppException(NetworkError()));
      await openNew(tester, picker: picker);

      await tester.tap(find.text('Choose from gallery'));
      await tester.pumpAndSettle();

      expect(
        find.text('The photo could not be uploaded. Try again.'),
        findsOneWidget,
      );
      expect(find.text('Remove photo'), findsNothing);
    });

    testWidgets('a denied camera says so and the gallery stays available', (
      tester,
    ) async {
      final picker = FakePhotoPicker(
        const PhotoPick.failed(PhotoPickFailure.cameraDenied),
      );
      await openNew(tester, picker: picker);

      await tester.tap(find.text('Take photo'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Camera permission was denied. You can still choose a photo from the gallery.',
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, 'Choose from gallery'),
            )
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('a photo can be removed', (tester) async {
      final picker = FakePhotoPicker(PhotoPick.photo(onePixelPhoto));
      when(() => repos.livestock.uploadAnimalImage(any()))
          .thenAnswer((_) async => '/uploads/animals/x.jpg');
      await openNew(tester, picker: picker);
      await tester.tap(find.text('Choose from gallery'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Remove photo'));
      await tester.pumpAndSettle();

      expect(find.text('Remove photo'), findsNothing);
    });
  });

  group('edit an animal', () {
    Future<GoRouter> openEdit(WidgetTester tester) async {
      final router = await pumpRoutes(tester, repos: repos);
      await openRoute(tester, router, animalEditLocation(1));
      return router;
    }

    testWidgets('loads the animal and saves against the version it read', (
      tester,
    ) async {
      AnimalDraft? sent;
      when(() => repos.livestock.updateAnimal(any(), any(), any()))
          .thenAnswer((call) async {
            sent = call.positionalArguments[1] as AnimalDraft;
            return _luna;
          });
      await openEdit(tester);

      expect(find.text('Edit animal'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'A-001'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Luna'), findsOneWidget);
      expect(find.widgetWithText(TextField, '410.5'), findsOneWidget);
      // The one registering several animals at once is not offered when editing.
      expect(find.text('Several (corral)'), findsNothing);

      await type(tester, 'Name', 'Luna II');
      await tapSave(tester);

      verify(() => repos.livestock.updateAnimal(1, any(), 3)).called(1);
      expect(sent!.name, 'Luna II');
      expect(sent!.status, 'Observacion');
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets(
      'a 412 shows the conflict; keeping mine sends the new version',
      (tester) async {
        var calls = 0;
        when(() => repos.livestock.updateAnimal(any(), any(), any()))
            .thenAnswer((_) async {
              if (calls++ == 0) {
                throw const AppException(
                  OutOfDateError(
                    currentVersion: 5,
                    differences: [
                      FieldDifference('name', 'Luna II', 'Luna Server'),
                    ],
                  ),
                );
              }
              return _luna;
            });
        await openEdit(tester);
        await type(tester, 'Name', 'Luna II');

        await tapSave(tester);

        expect(find.text('This item changed somewhere else'), findsOneWidget);
        expect(find.text('Yours: Luna II'), findsOneWidget);
        expect(find.text('Server: Luna Server'), findsOneWidget);
        await tester.tap(find.text('Keep mine'));
        await tester.pumpAndSettle();

        verify(() => repos.livestock.updateAnimal(1, any(), 3)).called(1);
        verify(() => repos.livestock.updateAnimal(1, any(), 5)).called(1);
        expect(find.text('home'), findsOneWidget);
      },
    );

    testWidgets('a 412 answered with the server version closes the form', (
      tester,
    ) async {
      when(() => repos.livestock.updateAnimal(any(), any(), any())).thenThrow(
        const AppException(
          OutOfDateError(
            currentVersion: 5,
            differences: [FieldDifference('name', 'Luna II', 'Luna Server')],
          ),
        ),
      );
      await openEdit(tester);
      await type(tester, 'Name', 'Luna II');
      await tapSave(tester);

      await tester.tap(find.text("Use the server's version"));
      await tester.pumpAndSettle();

      verify(() => repos.livestock.updateAnimal(any(), any(), any())).called(1);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('cancelling the conflict dialog keeps the edit open', (
      tester,
    ) async {
      when(() => repos.livestock.updateAnimal(any(), any(), any()))
          .thenThrow(const AppException(OutOfDateError(currentVersion: 5)));
      await openEdit(tester);
      await type(tester, 'Name', 'Luna II');
      await tapSave(tester);

      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();

      expect(find.text('Edit animal'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Luna II'), findsOneWidget);
    });

    testWidgets('without a connection an edit shows the message', (
      tester,
    ) async {
      when(() => repos.livestock.updateAnimal(any(), any(), any()))
          .thenThrow(const AppException(NetworkError()));
      await openEdit(tester);

      await tapSave(tester);

      expect(
        find.text(
          'Could not reach the server. Check your connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.text('Edit animal'), findsOneWidget);
    });

    testWidgets('an animal that is not in the cache closes the form', (
      tester,
    ) async {
      final router = await pumpRoutes(tester, repos: repos);
      await openRoute(tester, router, animalEditLocation(99));

      expect(find.text('home'), findsOneWidget);
    });
  });
}
