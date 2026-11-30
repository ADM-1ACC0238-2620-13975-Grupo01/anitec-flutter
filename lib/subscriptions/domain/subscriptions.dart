// Subscription and payment models translate provider status text into stable screen-facing domain states.

import '../../core/session/user_session.dart';

/// A monthly plan. [maxAnimals] is how many animals the plan allows.
class Plan {
  const Plan({
    required this.id,
    required this.name,
    required this.price,
    required this.maxAnimals,
    required this.isActive,
  });

  final int id;
  final String name;
  final double price;
  final int maxAnimals;
  final bool isActive;
}

/// API values of a subscription status.
abstract final class SubscriptionStatuses {
  static const active = 'Active';
}

/// The plan a user pays for. Dates are ISO (`yyyy-MM-dd`); [endsAt] is null while it has no end.
class Subscription {
  const Subscription({
    required this.id,
    required this.userId,
    required this.planId,
    required this.status,
    required this.startedAt,
    this.endsAt,
  });

  final int id;
  final int userId;
  final int planId;

  /// Raw API text; the screens map it to a label.
  final String status;
  final String startedAt;
  final String? endsAt;

  bool get isActive =>
      status.toLowerCase() == SubscriptionStatuses.active.toLowerCase();
}

/// What a payment status means for the screen. The API text is never shown.
enum PaymentStatus {
  paid,
  pending,
  failed,
  refunded,
  other;

  static PaymentStatus fromApi(String value) =>
      switch (value.trim().toLowerCase()) {
        'paid' => paid,
        'pending' => pending,
        'failed' => failed,
        'refunded' => refunded,
        _ => other,
      };
}

/// One charge. [paidAt] is the API date-time (`2026-10-20T15:30:00`).
class Payment {
  const Payment({
    required this.id,
    required this.amount,
    required this.currency,
    required this.provider,
    required this.status,
    required this.paidAt,
  });

  final int id;
  final double amount;
  final String currency;
  final String provider;
  final String status;
  final String paidAt;

  PaymentStatus get paymentStatus => PaymentStatus.fromApi(status);
  bool get isPaid => paymentStatus == PaymentStatus.paid;
}

/// A Stripe checkout the user has to complete in the browser.
class CheckoutSession {
  const CheckoutSession({required this.sessionId, required this.checkoutUrl});

  final String sessionId;
  final String checkoutUrl;

  /// The payment page must be a secure web address; anything else is not opened.
  Uri? get secureUri {
    final uri = Uri.tryParse(checkoutUrl);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
    return uri;
  }
}

/// What the server created once Stripe confirmed the payment.
class CheckoutResult {
  const CheckoutResult({required this.subscription, required this.payment});

  final Subscription subscription;
  final Payment payment;
}

/// The plans a user can choose.
abstract final class PlanAudience {
  static const _rancherPrefix = 'ganadero';
  static const _veterinarianPrefix = 'veterinario';

  /// The API does not say which role a plan is for, so the plan name does (the landing page lists them
  /// the same way): "Ganadero ..." for ranchers and "Veterinario ..." for veterinarians. A plan with any
  /// other name is offered to both, and inactive plans are never offered. Cheapest first.
  static List<Plan> forRole(List<Plan> plans, UserRole role) {
    final offered = plans.where((plan) {
      if (!plan.isActive) return false;
      final name = plan.name.toLowerCase();
      if (name.startsWith(_rancherPrefix)) return role == UserRole.rancher;
      if (name.startsWith(_veterinarianPrefix)) {
        return role == UserRole.veterinarian;
      }
      return true;
    }).toList();
    // Stable for equal prices, as the Kotlin sortedBy is.
    final indexed = offered.indexed.toList()
      ..sort((a, b) {
        final byPrice = a.$2.price.compareTo(b.$2.price);
        return byPrice != 0 ? byPrice : a.$1.compareTo(b.$1);
      });
    return [for (final (_, plan) in indexed) plan];
  }
}

/// How the browser sends the user back to the app after a Stripe checkout.
sealed class CheckoutReturn {
  const CheckoutReturn();
}

/// The user paid. [sessionId] is the checkout to confirm with the server; null when the link had none
/// or an untrusted one.
final class CheckoutSucceeded extends CheckoutReturn {
  const CheckoutSucceeded(this.sessionId);

  final String? sessionId;

  @override
  bool operator ==(Object other) =>
      other is CheckoutSucceeded && other.sessionId == sessionId;

  @override
  int get hashCode => Object.hash(CheckoutSucceeded, sessionId);
}

/// The user left the checkout without paying.
final class CheckoutCancelled extends CheckoutReturn {
  const CheckoutCancelled();

  @override
  bool operator ==(Object other) => other is CheckoutCancelled;

  @override
  int get hashCode => (CheckoutCancelled).hashCode;
}

/// Reads the links that bring the user back from Stripe.
abstract final class CheckoutReturnParser {
  static const _scheme = 'anitec';
  static const _host = 'subscriptions';
  static final _sessionIdPattern = RegExp(r'^[A-Za-z0-9_]{1,200}$');

  /// Reads `anitec://subscriptions/success?session_id=cs_test_...` and `anitec://subscriptions/cancel`.
  /// Any other link is not trusted and gives null; a session id with unexpected characters gives a
  /// success without id.
  static CheckoutReturn? parse(String? link) {
    if (link == null) return null;
    final Uri uri;
    try {
      uri = Uri.parse(link.trim());
    } on FormatException {
      return null;
    }
    if (uri.scheme.toLowerCase() != _scheme ||
        uri.host.toLowerCase() != _host ||
        uri.hasPort ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    return switch (_trimSlashes(uri.path)) {
      'success' => CheckoutSucceeded(_sessionId(uri.query)),
      'cancel' => const CheckoutCancelled(),
      _ => null,
    };
  }

  /// True for a session id made only of letters, digits and `_`, at most 200 characters.
  static bool isValidSessionId(String value) =>
      _sessionIdPattern.hasMatch(value);

  static String _trimSlashes(String path) =>
      path.replaceAll(RegExp(r'^/+|/+$'), '');

  /// First `session_id` of the raw query; the value is not decoded, so an encoded character fails the
  /// strict pattern instead of slipping through.
  static String? _sessionId(String query) {
    for (final pair in query.split('&')) {
      final parts = pair.split('=');
      if (parts.length >= 2 && parts.first == 'session_id') {
        final value = pair.substring(pair.indexOf('=') + 1);
        return isValidSessionId(value) ? value : null;
      }
    }
    return null;
  }
}

/// Plans, subscription and payments of the signed-in user. Nothing is cached: they are read from the
/// server each time they are shown.
abstract interface class SubscriptionsRepository {
  /// Every plan the server offers.
  Future<List<Plan>> plans();

  /// The user's active subscription, or null when there is none.
  Future<Subscription?> activeSubscription(int userId);

  /// Payments of the user, newest first.
  Future<List<Payment>> payments(int userId);

  /// Opens a Stripe checkout for [planId]; the user pays in the browser.
  Future<CheckoutSession> startCheckout(int planId);

  /// Asks the server to check the checkout with Stripe and create the subscription.
  Future<CheckoutResult> confirmCheckout(String sessionId);
}
