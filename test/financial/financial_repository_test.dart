import 'package:anitec_flutter/core/database/app_database.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/core/outbox/offline_create.dart';
import 'package:anitec_flutter/core/outbox/outbox.dart';
import 'package:anitec_flutter/financial/data/financial_repository_impl.dart';
import 'package:anitec_flutter/financial/domain/financial_record.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/db.dart';
import '../support/fakes.dart';

const draft = FinancialDraft(
  ownerId: 7,
  type: FinancialTypes.income,
  category: FinancialCategories.milkSale,
  amount: 100,
  date: '2026-10-23',
  description: 'Milk',
);

Map<String, dynamic> serverRecord({
  int id = 1,
  num amount = 100,
  int version = 1,
  String description = 'Milk',
}) => {
  'id': id,
  'ownerId': 7,
  'type': 'Ingreso',
  'category': 'Venta de leche',
  'amount': amount,
  'date': '2026-10-23',
  'description': description,
  'version': version,
};

void main() {
  late FakeAdapter adapter;
  late AppDatabase db;
  late FinancialRepositoryImpl repository;

  FinancialRepositoryImpl build() => FinancialRepositoryImpl(
    fakeDio(adapter),
    db,
    () => rancherSession,
    OutboxQueue(db),
  );

  setUp(() {
    db = memoryDb();
    adapter = FakeAdapter({});
    repository = build();
  });

  Future<List<FinancialRecord>> cached() => repository.watchRecords().first;

  group('create', () {
    test(
      'sends every field with an Idempotency-Key and caches the answer',
      () async {
        adapter.responses['POST financial-records'] = (
          201,
          serverRecord(id: 5, version: 1),
        );

        final result = await repository.create(draft);

        expect(result, isA<Created<FinancialRecord>>());
        final request = adapter.requests.single;
        expect(request.method, 'POST');
        expect(request.headers['Idempotency-Key'], isNotEmpty);
        expect(request.body, {
          'ownerId': 7,
          'type': 'Ingreso',
          'category': 'Venta de leche',
          'amount': 100.0,
          'date': '2026-10-23',
          'description': 'Milk',
        });
        expect((await cached()).single.id, 5);
        expect(await db.select(db.pendingOperations).get(), isEmpty);
      },
    );

    test(
      'without a connection it queues the record under a negative id',
      () async {
        adapter.offline = true;

        final result = await repository.create(draft);

        final queued = result as Queued<FinancialRecord>;
        expect(queued.localId, lessThan(0));
        final local = (await cached()).single;
        expect(local.id, queued.localId);
        expect(local.amount, 100);
        expect(local.type, FinancialTypes.income);
        final operation = (await db.select(db.pendingOperations).get()).single;
        expect(operation.kind, OutboxKinds.createFinancialRecord);
        expect(operation.localId, queued.localId);
        // The queued attempt reuses the key of the online one.
        expect(
          operation.idempotencyKey,
          adapter.requests.single.headers['Idempotency-Key'],
        );
      },
    );

    test('a refused record is not queued', () async {
      adapter.responses['POST financial-records'] = (400, {'error': 'x'});

      await expectLater(
        repository.create(draft),
        throwsA(
          isA<AppException>().having(
            (e) => e.error,
            'error',
            isA<ValidationError>(),
          ),
        ),
      );
      expect(await db.select(db.pendingOperations).get(), isEmpty);
      expect(await cached(), isEmpty);
    });
  });

  group('update', () {
    setUp(() async {
      adapter.responses['GET financial-records'] = (
        200,
        [serverRecord(version: 3)],
      );
      await repository.refresh();
      adapter.requests.clear();
    });

    test(
      'sends If-Match with the version and every field, then caches the answer',
      () async {
        adapter.responses['PUT financial-records/1'] = (
          200,
          serverRecord(amount: 120.5, version: 4),
        );

        final saved = await repository.update(
          1,
          const FinancialDraft(
            ownerId: 7,
            type: FinancialTypes.income,
            category: FinancialCategories.milkSale,
            amount: 120.5,
            date: '2026-10-23',
            description: 'Milk',
          ),
          version: 3,
        );

        final request = adapter.requests.single;
        expect(request.method, 'PUT');
        expect(request.headers['If-Match'], '"3"');
        expect((request.body as Map).keys, {
          'ownerId',
          'type',
          'category',
          'amount',
          'date',
          'description',
        });
        expect(saved.version, 4);
        final row = (await cached()).single;
        expect(row.amount, 120.5);
        expect(row.version, 4);
      },
    );

    test('a 412 caches the server copy and reports what differs', () async {
      adapter.responses['PUT financial-records/1'] = (
        412,
        {
          'message': 'changed',
          'currentVersion': 5,
          // The server writes whole amounts without a decimal point.
          'current': serverRecord(
            amount: 100,
            version: 5,
            description: 'Other',
          ),
        },
      );

      Object? error;
      try {
        await repository.update(
          1,
          const FinancialDraft(
            ownerId: 7,
            type: FinancialTypes.income,
            category: FinancialCategories.milkSale,
            amount: 100,
            date: '2026-10-23',
            description: 'Mine',
          ),
          version: 3,
        );
      } on AppException catch (e) {
        error = e.error;
      }

      final outOfDate = error as OutOfDateError;
      expect(outOfDate.currentVersion, 5);
      // The amount is the same, so only the description differs.
      expect(
        [for (final d in outOfDate.differences) (d.key, d.mine, d.server)],
        [('description', 'Mine', 'Other')],
      );
      final row = (await cached()).single;
      expect(row.version, 5);
      expect(row.description, 'Other');
    });

    test('without a connection it fails and keeps the cached record', () async {
      adapter.offline = true;

      await expectLater(
        repository.update(1, draft, version: 3),
        throwsA(
          isA<AppException>().having(
            (e) => e.error,
            'error',
            isA<NetworkError>(),
          ),
        ),
      );
      expect((await cached()).single.version, 3);
      expect(await db.select(db.pendingOperations).get(), isEmpty);
    });
  });

  group('delete', () {
    setUp(() async {
      adapter.responses['GET financial-records'] = (
        200,
        [serverRecord(version: 3), serverRecord(id: 2, version: 1)],
      );
      await repository.refresh();
      adapter.requests.clear();
    });

    test('sends If-Match and drops the record from the cache', () async {
      adapter.responses['DELETE financial-records/1'] = (204, null);

      await repository.delete(1, version: 3);

      final request = adapter.requests.single;
      expect(request.method, 'DELETE');
      expect(request.headers['If-Match'], '"3"');
      expect([for (final r in await cached()) r.id], [2]);
    });

    test('a 412 keeps the record, with the server copy', () async {
      adapter.responses['DELETE financial-records/1'] = (
        412,
        {
          'currentVersion': 6,
          'current': serverRecord(version: 6, description: 'Edited'),
        },
      );

      await expectLater(
        repository.delete(1, version: 3),
        throwsA(
          isA<AppException>().having(
            (e) => e.error,
            'error',
            isA<OutOfDateError>(),
          ),
        ),
      );
      final kept = (await cached()).firstWhere((r) => r.id == 1);
      expect(kept.version, 6);
      expect(kept.description, 'Edited');
    });

    test('without a connection the record stays', () async {
      adapter.offline = true;

      await expectLater(
        repository.delete(1, version: 3),
        throwsA(isA<AppException>()),
      );
      expect(await cached(), hasLength(2));
    });
  });
}
