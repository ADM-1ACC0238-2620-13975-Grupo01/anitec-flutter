import 'package:anitec_flutter/core/network/api_headers.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/core/network/conflicts.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/db.dart';
import '../support/fakes.dart';

void main() {
  group('differencesBetween', () {
    test('lists the labelled fields that differ', () {
      final differences = differencesBetween(
        {'name': 'Luna', 'weight': 410, 'status': 'Saludable', 'id': 1},
        {'name': 'Luna', 'weight': 395.5, 'status': 'Vendido', 'id': 2},
      );
      expect(differences.map((d) => d.key), ['weight', 'status']);
      expect(differences.first.mine, '410');
      expect(differences.first.server, '395.5');
    });

    test('ignores ids, versions and the photo', () {
      expect(
        differencesBetween(
          {'id': 1, 'version': 1, 'imageUrl': 'a'},
          {'id': 2, 'version': 2, 'imageUrl': 'b'},
        ),
        isEmpty,
      );
    });

    test('blank and missing count as the same', () {
      expect(
        differencesBetween(
          {'description': '', 'diagnosis': null},
          {'description': null},
        ),
        isEmpty,
      );
    });

    test('a field only the user filled is a difference', () {
      final differences = differencesBetween(
        {'treatment': 'Penicilina'},
        {'treatment': ''},
      );
      expect(differences.single.server, '—');
    });
  });

  group('If-Match and Idempotency-Key', () {
    test('If-Match is the quoted version', () {
      expect(ifMatchOf(3), '"3"');
      expect(ifMatchOf(null), isNull);
      expect(ApiHeaders.ifMatch(3).headers, {'If-Match': '"3"'});
      expect(ApiHeaders.ifMatch(null).headers, isEmpty);
    });

    test('every key is new and long enough to be unique', () {
      final keys = {for (var i = 0; i < 50; i++) newIdempotencyKey()};
      expect(keys, hasLength(50));
      expect(keys.first.length, greaterThan(30));
    });

    test('the headers reach the request', () async {
      final adapter = FakeAdapter({
        'PUT animals/1': (200, <String, dynamic>{}),
      });
      final dio = fakeDio(adapter);

      await dio.put<Object?>('animals/1', options: ApiHeaders.ifMatch(4));

      expect(adapter.requests.single.headers['If-Match'], '"4"');
    });
  });

  group('412 answers', () {
    late FakeAdapter adapter;
    late Dio dio;

    setUp(() {
      adapter = FakeAdapter({
        'PUT animals/1': (
          412,
          {
            'message': 'changed',
            'currentVersion': 5,
            'current': {'id': 1, 'name': 'Luna', 'weight': 395.5},
          },
        ),
      });
      dio = fakeDio(adapter);
    });

    Future<void> save() => guardApi(
      () => dio.put<Object?>('animals/1', options: ApiHeaders.ifMatch(4)),
    );

    test('become an out-of-date error with the server copy', () async {
      try {
        await save();
        fail('expected a conflict');
      } on AppException catch (e) {
        final error = e.error as OutOfDateError;
        expect(error.currentVersion, 5);
        expect(error.serverCopy!['weight'], 395.5);
      }
    });

    test('a body of another shape still gives the error', () async {
      adapter.responses['PUT animals/1'] = (412, 'nope');
      await expectLater(
        save(),
        throwsA(
          isA<AppException>().having(
            (e) => e.error,
            'error',
            isA<OutOfDateError>(),
          ),
        ),
      );
    });

    test(
      'explainingConflict keeps the server copy and reports what differs',
      () async {
        Map<String, dynamic>? kept;

        try {
          await explainingConflict<void>(
            save,
            mine: {'name': 'Luna', 'weight': 410},
            keepServerCopy: (server) async => kept = server,
          );
          fail('expected a conflict');
        } on AppException catch (e) {
          final error = e.error as OutOfDateError;
          expect(kept!['weight'], 395.5);
          expect(error.differences.single.key, 'weight');
          expect(error.differences.single.mine, '410');
          expect(error.differences.single.server, '395.5');
        }
      },
    );

    test('other failures pass through untouched', () async {
      adapter.responses['PUT animals/1'] = (500, null);
      var kept = false;

      await expectLater(
        explainingConflict<void>(
          save,
          mine: const {},
          keepServerCopy: (_) async => kept = true,
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.error,
            'error',
            isA<ServerError>(),
          ),
        ),
      );
      expect(kept, isFalse);
    });
  });
}
