// Feature context: subscriptions dependency providers and the return from the Stripe checkout.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/network/network_providers.dart';
import 'data/platform_checkout_services.dart';
import 'data/subscriptions_repository_impl.dart';
import 'domain/checkout_ports.dart';
import 'domain/subscriptions.dart';
import 'subscriptions_paths.dart';

/// Subscriptions repository over the API.
final subscriptionsRepositoryProvider = Provider<SubscriptionsRepository>(
  (ref) => SubscriptionsRepositoryImpl(ref.watch(dioProvider)),
);

/// Opens the payment page. Tests replace it.
final checkoutLauncherProvider = Provider<CheckoutLauncher>(
  (ref) => const UrlLauncherCheckoutLauncher(),
);

/// Links that open the app. Tests replace it.
final deepLinkSourceProvider = Provider<DeepLinkSource>(
  (ref) => const AppLinksDeepLinkSource(),
);

/// Holds the link that brought the user back from the Stripe checkout until the navigation takes it.
class CheckoutReturns extends Notifier<CheckoutReturn?> {
  @override
  CheckoutReturn? build() => null;

  /// Keeps the return described by [link]; links that are not a checkout return are ignored.
  void onLink(String? link) {
    final parsed = CheckoutReturnParser.parse(link);
    if (parsed != null) state = parsed;
  }

  /// Returns the pending return and clears it, so two listeners never show it twice.
  CheckoutReturn? take() {
    final pending = state;
    state = null;
    return pending;
  }
}

/// The return from the checkout that has not been shown yet.
final checkoutReturnsProvider =
    NotifierProvider<CheckoutReturns, CheckoutReturn?>(CheckoutReturns.new);

/// Listens to the deep links and opens the result screen on [router] when the checkout returns.
///
/// Watch it once at start-up (`ref.watch(checkoutReturnNavigationProvider(router))`) so a link that
/// opens the app on any screen is handled; the subscriptions screen also watches it, so the flow works
/// while that screen is open.
final checkoutReturnNavigationProvider = Provider.family<void, GoRouter>((
  ref,
  router,
) {
  final returns = ref.read(checkoutReturnsProvider.notifier);
  final subscription = ref
      .watch(deepLinkSourceProvider)
      .links
      .listen(returns.onLink, onError: (Object _) {});
  ref.onDispose(subscription.cancel);
  void show(CheckoutReturn? pending) {
    final taken = pending == null ? null : returns.take();
    if (taken != null) router.push(SubscriptionsPaths.resultFor(taken));
  }

  ref.listen(checkoutReturnsProvider, (_, next) => show(next));
  show(ref.read(checkoutReturnsProvider));
});
