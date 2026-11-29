// Feature context: subscriptions API JSON to domain objects.

import '../../core/network/json_reader.dart';
import '../domain/subscriptions.dart';

Plan planFromJson(Map<String, dynamic> json) => Plan(
  id: json.intOf('id'),
  name: json.stringOf('name'),
  price: json.doubleOrNull('price') ?? 0,
  maxAnimals: json.intOrNull('maxAnimals') ?? 0,
  isActive: json['isActive'] as bool? ?? false,
);

Subscription subscriptionFromJson(Map<String, dynamic> json) => Subscription(
  id: json.intOf('id'),
  userId: json.intOrNull('userId') ?? 0,
  planId: json.intOrNull('planId') ?? 0,
  status: json.stringOf('status'),
  startedAt: json.stringOf('startedAt'),
  endsAt: json.stringOrNull('endsAt'),
);

Payment paymentFromJson(Map<String, dynamic> json) => Payment(
  id: json.intOf('id'),
  amount: json.doubleOrNull('amount') ?? 0,
  currency: json.stringOf('currency'),
  provider: json.stringOf('provider'),
  status: json.stringOf('status'),
  paidAt: json.stringOf('paidAt'),
);

CheckoutSession checkoutSessionFromJson(Map<String, dynamic> json) =>
    CheckoutSession(
      sessionId: json.stringOf('sessionId'),
      checkoutUrl: json.stringOf('checkoutUrl'),
    );

CheckoutResult checkoutResultFromJson(Map<String, dynamic> json) =>
    CheckoutResult(
      subscription: subscriptionFromJson(
        (json['subscription'] as Map<dynamic, dynamic>? ?? const {})
            .cast<String, dynamic>(),
      ),
      payment: paymentFromJson(
        (json['payment'] as Map<dynamic, dynamic>? ?? const {})
            .cast<String, dynamic>(),
      ),
    );
