// Feature context: paths of the subscriptions screens.

import 'domain/subscriptions.dart';

abstract final class SubscriptionsPaths {
  static const subscriptions = '/subscriptions';

  /// Shown when the browser sends the user back from the Stripe checkout.
  static const result = '/subscriptions/result';

  /// Location of the result screen for a return. The session id was validated by the parser, so it is
  /// safe in a query.
  static String resultFor(CheckoutReturn value) => switch (value) {
    CheckoutSucceeded(:final sessionId) =>
      sessionId == null ? result : '$result?session_id=$sessionId',
    CheckoutCancelled() => '$result?cancelled=true',
  };

  /// The return a result location describes; the session id is checked again, because any link can
  /// open a route.
  static CheckoutReturn returnOf(Map<String, String> query) {
    if (query['cancelled'] == 'true') return const CheckoutCancelled();
    final id = query['session_id'];
    return CheckoutSucceeded(
      id != null && CheckoutReturnParser.isValidSessionId(id) ? id : null,
    );
  }
}
