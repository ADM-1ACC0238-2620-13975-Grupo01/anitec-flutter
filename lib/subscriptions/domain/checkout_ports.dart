// Feature context: the two platform services of the checkout, behind interfaces so tests can fake them.

/// Opens the Stripe payment page outside the app.
abstract interface class CheckoutLauncher {
  /// Opens [url] in a browser tab. False when the device has no browser able to show it.
  Future<bool> open(Uri url);
}

/// Links that open the app, such as `anitec://subscriptions/success?session_id=...`.
abstract interface class DeepLinkSource {
  /// Every link that opens the app, including the one that started it.
  Stream<String> get links;
}
