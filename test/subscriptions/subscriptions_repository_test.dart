import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/subscriptions/data/subscriptions_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/db.dart';
import '../support/fakes.dart';

const _plan = {
  'id': 2,
  'name': 'Ganadero Plus',
  'price': 59.9,
  'maxAnimals': 100,
  'isActive': true,
};

const _subscription = {
  'id': 5,
  'userId': 7,
  'planId': 2,
  'status': 'Active',
  'startedAt': '2026-10-01',
  'endsAt': null,
};

const _payment = {
  'id': 9,
  'amount': 59.9,
  'currency': 'PEN',
  'provider': 'Stripe',
  'status': 'Paid',
  'paidAt': '2026-10-01T10:00:00',
};

SubscriptionsRepositoryImpl repo(FakeAdapter adapter) =>
    SubscriptionsRepositoryImpl(fakeDio(adapter));

Matcher failsWith<T extends AppError>() =>
    throwsA(isA<AppException>().having((e) => e.error, 'error', isA<T>()));

void main() {
  test('plans are read from subscription-plans', () async {
    final adapter = FakeAdapter({
      'GET subscription-plans': (
        200,
        [
          _plan,
          {'id': 3, 'name': 'Sin campos'},
        ],
      ),
    });
    final plans = await repo(adapter).plans();
    expect(plans, hasLength(2));
    expect(plans.first.name, 'Ganadero Plus');
    expect(plans.first.price, 59.9);
    expect(plans.first.maxAnimals, 100);
    expect(plans.first.isActive, isTrue);
    // A plan the server sends without optional fields is read as inactive, never as an error.
    expect(plans.last.isActive, isFalse);
    expect(plans.last.price, 0);
  });

  group('active subscription', () {
    test('is read for the user', () async {
      final adapter = FakeAdapter({
        'GET subscriptions/users/7/active': (200, _subscription),
      });
      final subscription = await repo(adapter).activeSubscription(7);
      expect(subscription?.planId, 2);
      expect(subscription?.isActive, isTrue);
      expect(subscription?.endsAt, isNull);
    });

    test('is null when the server answers 404: no subscription yet', () async {
      final adapter = FakeAdapter({});
      expect(await repo(adapter).activeSubscription(7), isNull);
      expect(adapter.requests.single.path, 'subscriptions/users/7/active');
    });

    test('keeps other failures as errors', () async {
      final adapter = FakeAdapter({
        'GET subscriptions/users/7/active': (500, null),
      });
      await expectLater(
        repo(adapter).activeSubscription(7),
        failsWith<ServerError>(),
      );
      adapter.offline = true;
      await expectLater(
        repo(adapter).activeSubscription(7),
        failsWith<NetworkError>(),
      );
    });
  });

  test('payments come newest first', () async {
    final adapter = FakeAdapter({
      'GET subscriptions/users/7/payments': (
        200,
        [
          {..._payment, 'id': 1, 'paidAt': '2026-08-01T10:00:00'},
          {..._payment, 'id': 3, 'paidAt': '2026-10-01T10:00:00'},
          {..._payment, 'id': 2, 'paidAt': '2026-09-01T10:00:00'},
        ],
      ),
    });
    expect((await repo(adapter).payments(7)).map((p) => p.id), [3, 2, 1]);
  });

  test('start checkout sends every field, with the Android platform', () async {
    final adapter = FakeAdapter({
      'POST subscriptions/stripe-checkout': (
        200,
        {
          'sessionId': 'cs_test_1',
          'checkoutUrl': 'https://checkout.stripe.com/x',
        },
      ),
    });
    final session = await repo(adapter).startCheckout(2);
    expect(session.sessionId, 'cs_test_1');
    expect(session.checkoutUrl, 'https://checkout.stripe.com/x');
    expect(adapter.requests.single.body, {'planId': 2, 'platform': 'android'});
    expect(adapter.requests.single.headers['Authorization'], 'Bearer token');
  });

  test('confirm reads the subscription and the payment', () async {
    final adapter = FakeAdapter({
      'GET subscriptions/stripe-checkout/cs_test_1/confirm': (
        200,
        {'subscription': _subscription, 'payment': _payment},
      ),
    });
    final result = await repo(adapter).confirmCheckout('cs_test_1');
    expect(result.subscription.planId, 2);
    expect(result.payment.isPaid, isTrue);
    expect(result.payment.amount, 59.9);
  });

  test('confirm answers 400 as a validation error', () async {
    final adapter = FakeAdapter({
      'GET subscriptions/stripe-checkout/cs_test_1/confirm': (400, null),
    });
    await expectLater(
      repo(adapter).confirmCheckout('cs_test_1'),
      failsWith<ValidationError>(),
    );
  });

  test('confirm never puts a session id with slashes in the path', () async {
    final adapter = FakeAdapter({});
    await expectLater(
      repo(adapter).confirmCheckout('a/../b'),
      throwsA(isA<AppException>()),
    );
    expect(adapter.requests.single.path, isNot(contains('/../')));
  });
}
