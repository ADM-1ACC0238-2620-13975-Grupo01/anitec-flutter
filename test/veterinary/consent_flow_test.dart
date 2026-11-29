import 'package:anitec_flutter/consent/data/consent_repository_impl.dart';
import 'package:anitec_flutter/consent/domain/consent.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/livestock/data/livestock_repository_impl.dart';
import 'package:anitec_flutter/veterinary/data/veterinary_repository_impl.dart';
import 'package:anitec_flutter/veterinary/domain/vet_client.dart';
import 'package:anitec_flutter/veterinary/domain/vet_scope.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/db.dart';
import '../support/fakes.dart';
import 'fake_backend.dart';

/// The whole consent flow of the sync contract, the veterinarian on one device and Ana on another:
/// request -> accept -> patients appear -> revoke -> patients disappear.
void main() {
  late FakeBackend backend;
  late VeterinaryRepositoryImpl veterinary;
  late LivestockRepositoryImpl livestock;
  late ConsentRepositoryImpl consent;

  setUp(() {
    backend = FakeBackend();
    final vetDio = fakeDio(backend.adapter);
    final db = memoryDb();
    veterinary = VeterinaryRepositoryImpl(
      vetDio,
      db,
      () => veterinarianSession,
    );
    livestock = LivestockRepositoryImpl(vetDio, db, () => veterinarianSession);
    consent = ConsentRepositoryImpl(
      fakeDio(backend.adapter),
      () => rancherSession,
    );
  });

  /// The refresh the app runs: the clients first, because the rest depends on them.
  Future<void> refreshVeterinarian() async {
    await veterinary.refresh();
    await livestock.refresh();
  }

  Future<VetData> read() async => VetData(
    clients: await veterinary.watchClients().first,
    herds: await livestock.watchHerds().first,
    animals: await livestock.watchAnimals().first,
    events: const [],
    activities: const [],
    today: today,
  );

  test(
    'a veterinarian sees the patients only while the rancher allows it',
    () async {
      // The veterinarian asks Ana for access: nothing of Ana is visible yet.
      expect(
        (await veterinary.availableRanchers()).map((r) => r.username),
        containsAll(['ana', 'beto']),
      );
      await veterinary.addClient(7);
      await refreshVeterinarian();
      var data = await read();
      expect(data.clients.single.status, ClientStatuses.pending);
      expect(VetScope.patients(data), isEmpty);
      expect(
        VetScope.summaries(data).single.farmNames,
        isEmpty,
        reason: 'a pending client has no figures',
      );

      // Ana sees the request and accepts it.
      final request = (await consent.links()).pending.single;
      expect(request.id, FakeBackend.anaLinkId);
      expect(request.displayName, 'Vera Vet');
      await consent.accept(request.id);

      // The patients of Ana appear after the veterinarian refreshes.
      await refreshVeterinarian();
      data = await read();
      expect(data.clients.single.isAccepted, isTrue);
      expect(VetScope.patients(data).map((p) => p.animal.name), [
        'Luna',
        'Mora',
      ]);
      expect(VetScope.patients(data).first.ownerName, 'Ana Pérez');
      expect(VetScope.dashboard(data).clientCount, 1);

      // Ana revokes the access: the patients disappear and the veterinarian keeps the link as revoked.
      await consent.revoke(request.id);
      await refreshVeterinarian();
      data = await read();
      expect(data.clients.single.status, ClientStatuses.revoked);
      expect(VetScope.patients(data), isEmpty);
      expect(data.herds, isEmpty, reason: 'the farms left the cache');
      expect(VetScope.dashboard(data).clientCount, 0);

      // The veterinarian can ask again; the same link goes back to pending.
      await veterinary.addClient(7);
      expect((await veterinary.watchClients().first).single.isPending, isTrue);
    },
  );

  test('a rejected request gives no access', () async {
    await veterinary.addClient(7);
    final request = (await consent.links()).pending.single;

    await consent.reject(request.id);
    await refreshVeterinarian();

    final data = await read();
    expect(data.clients.single.status, ClientStatuses.rejected);
    expect(VetScope.patients(data), isEmpty);
    expect((await consent.links()).closed.single.status, LinkStatus.rejected);
  });

  test(
    'answering twice or asking twice is a conflict and changes nothing',
    () async {
      await veterinary.addClient(7);
      await expectLater(
        veterinary.addClient(7),
        throwsA(
          isA<AppException>().having((e) => e.error, 'e', isA<ConflictError>()),
        ),
      );
      await consent.accept(FakeBackend.anaLinkId);

      await expectLater(
        consent.accept(FakeBackend.anaLinkId),
        throwsA(
          isA<AppException>().having((e) => e.error, 'e', isA<ConflictError>()),
        ),
      );
      expect(backend.anaLink, ClientStatuses.accepted);
    },
  );

  test('withdrawing the request removes the link', () async {
    await veterinary.addClient(7);

    await veterinary.removeClient(7);

    expect(await veterinary.watchClients().first, isEmpty);
    expect(await consent.links(), isEmpty);
  });
}
