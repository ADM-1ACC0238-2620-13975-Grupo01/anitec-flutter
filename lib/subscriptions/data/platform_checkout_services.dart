// Feature context: url_launcher and app_links behind the checkout ports.

import 'package:app_links/app_links.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/checkout_ports.dart';

/// Opens the payment page in a Custom Tab; falls back to the default browser when Custom Tabs are not
/// available. The tab sends the user back to the app through the `anitec://` link.
class UrlLauncherCheckoutLauncher implements CheckoutLauncher {
  const UrlLauncherCheckoutLauncher();

  @override
  Future<bool> open(Uri url) async {
    for (final mode in const [
      LaunchMode.inAppBrowserView,
      LaunchMode.externalApplication,
    ]) {
      try {
        if (await launchUrl(url, mode: mode)) return true;
      } on PlatformException {
        // No application for this mode: try the next one.
      }
    }
    return false;
  }
}

/// Deep links from the `app_links` plugin.
class AppLinksDeepLinkSource implements DeepLinkSource {
  const AppLinksDeepLinkSource();

  @override
  Stream<String> get links => AppLinks().stringLinkStream;
}
