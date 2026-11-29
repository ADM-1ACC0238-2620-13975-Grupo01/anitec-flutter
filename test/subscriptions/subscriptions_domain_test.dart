import 'package:anitec_flutter/core/session/user_session.dart';
import 'package:anitec_flutter/subscriptions/domain/subscriptions.dart';
import 'package:anitec_flutter/subscriptions/subscriptions_paths.dart';
import 'package:flutter_test/flutter_test.dart';

Plan plan(int id, String name, double price, {bool active = true}) =>
    Plan(id: id, name: name, price: price, maxAnimals: 10, isActive: active);

void main() {
  group('PlanAudience', () {
    final plans = [
      plan(1, 'Veterinario Pro', 80),
      plan(2, 'Ganadero Plus', 60),
      plan(3, 'Ganadero Basico', 20),
      plan(4, 'Cooperativa', 40),
      plan(5, 'Ganadero Viejo', 10, active: false),
      plan(6, 'ganadero minúsculas', 20),
    ];

    test('a rancher sees Ganadero and unprefixed plans, cheapest first', () {
      expect(PlanAudience.forRole(plans, UserRole.rancher).map((p) => p.id), [
        3,
        6,
        4,
        2,
      ]);
    });

    test('a veterinarian sees Veterinario and unprefixed plans', () {
      expect(
        PlanAudience.forRole(plans, UserRole.veterinarian).map((p) => p.id),
        [4, 1],
      );
    });

    test('inactive plans are never offered', () {
      expect(
        PlanAudience.forRole(plans, UserRole.rancher).any((p) => p.id == 5),
        isFalse,
      );
    });
  });

  test('a subscription is active when its status says Active', () {
    Subscription of(String status) => Subscription(
      id: 1,
      userId: 7,
      planId: 2,
      status: status,
      startedAt: '2026-10-01',
    );
    expect(of('Active').isActive, isTrue);
    expect(of('active').isActive, isTrue);
    expect(of('Cancelled').isActive, isFalse);
    expect(of('').isActive, isFalse);
  });

  test('payment statuses map to a known meaning, never to raw text', () {
    expect(PaymentStatus.fromApi('Paid'), PaymentStatus.paid);
    expect(PaymentStatus.fromApi(' paid '), PaymentStatus.paid);
    expect(PaymentStatus.fromApi('Pending'), PaymentStatus.pending);
    expect(PaymentStatus.fromApi('Failed'), PaymentStatus.failed);
    expect(PaymentStatus.fromApi('Refunded'), PaymentStatus.refunded);
    expect(PaymentStatus.fromApi('requires_action'), PaymentStatus.other);
  });

  test('the checkout page must be a secure web address', () {
    Uri? open(String url) =>
        CheckoutSession(sessionId: 'cs_1', checkoutUrl: url).secureUri;
    expect(open('https://checkout.stripe.com/c/pay/cs_1'), isNotNull);
    expect(open('http://checkout.stripe.com/c/pay/cs_1'), isNull);
    expect(open('javascript:alert(1)'), isNull);
    expect(open('intent://scan#Intent;end'), isNull);
    expect(open('https://'), isNull);
    expect(open(''), isNull);
  });

  group('result location', () {
    test('round trips a success and a cancel', () {
      for (final value in <CheckoutReturn>[
        const CheckoutSucceeded('cs_test_1'),
        const CheckoutSucceeded(null),
        const CheckoutCancelled(),
      ]) {
        final uri = Uri.parse(SubscriptionsPaths.resultFor(value));
        expect(uri.path, SubscriptionsPaths.result);
        expect(SubscriptionsPaths.returnOf(uri.queryParameters), value);
      }
    });

    test('checks the session id again', () {
      expect(
        SubscriptionsPaths.returnOf({'session_id': '../x'}),
        const CheckoutSucceeded(null),
      );
    });
  });
}
