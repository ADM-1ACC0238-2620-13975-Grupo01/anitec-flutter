// Feature context: subscriptions data access over the API; nothing is cached.

import 'package:dio/dio.dart';

import '../../core/network/app_error.dart';
import '../../core/network/json_reader.dart';
import '../domain/subscriptions.dart';
import 'subscriptions_mappers.dart';

/// [SubscriptionsRepository] over `subscription-plans` and `subscriptions/...`.
class SubscriptionsRepositoryImpl implements SubscriptionsRepository {
  const SubscriptionsRepositoryImpl(this._dio);

  /// `platform = "android"` makes Stripe return to the API page that reopens the app through the
  /// `anitec://` link, the same page the native Android app uses.
  static const checkoutPlatform = 'android';

  final Dio _dio;

  @override
  Future<List<Plan>> plans() => guardApi(() async {
    final response = await _dio.get<Object?>('subscription-plans');
    return jsonList(response.data).map(planFromJson).toList();
  });

  /// The API answers 404 when the user has no active subscription, which is a normal state.
  @override
  Future<Subscription?> activeSubscription(int userId) async {
    try {
      return await guardApi(() async {
        final response = await _dio.get<Object?>(
          'subscriptions/users/$userId/active',
        );
        return subscriptionFromJson(
          (response.data as Map<dynamic, dynamic>).cast<String, dynamic>(),
        );
      });
    } on AppException catch (e) {
      if (e.error is NotFoundError) return null;
      rethrow;
    }
  }

  @override
  Future<List<Payment>> payments(int userId) => guardApi(() async {
    final response = await _dio.get<Object?>(
      'subscriptions/users/$userId/payments',
    );
    final payments = jsonList(response.data).map(paymentFromJson).toList()
      ..sort((a, b) => b.paidAt.compareTo(a.paidAt));
    return payments;
  });

  @override
  Future<CheckoutSession> startCheckout(int planId) => guardApi(() async {
    final response = await _dio.post<Object?>(
      'subscriptions/stripe-checkout',
      data: {'planId': planId, 'platform': checkoutPlatform},
    );
    return checkoutSessionFromJson(
      (response.data as Map<dynamic, dynamic>).cast<String, dynamic>(),
    );
  });

  @override
  Future<CheckoutResult> confirmCheckout(
    String sessionId,
  ) => guardApi(() async {
    final response = await _dio.get<Object?>(
      'subscriptions/stripe-checkout/${Uri.encodeComponent(sessionId)}/confirm',
    );
    return checkoutResultFromJson(
      (response.data as Map<dynamic, dynamic>).cast<String, dynamic>(),
    );
  });
}
