import 'dart:async';

import 'package:anitec_flutter/core/designsystem/theme.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/core/session/session_controller.dart';
import 'package:anitec_flutter/l10n/app_localizations.dart';
import 'package:anitec_flutter/subscriptions/domain/checkout_ports.dart';
import 'package:anitec_flutter/subscriptions/domain/subscriptions.dart';
import 'package:anitec_flutter/subscriptions/subscriptions_providers.dart';
import 'package:anitec_flutter/subscriptions/subscriptions_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/fakes.dart';

Plan plan(
  int id,
  String name,
  double price, {
  int maxAnimals = 50,
  bool active = true,
}) => Plan(
  id: id,
  name: name,
  price: price,
  maxAnimals: maxAnimals,
  isActive: active,
);

Subscription subscription({int planId = 2, String status = 'Active'}) =>
    Subscription(
      id: 5,
      userId: 7,
      planId: planId,
      status: status,
      startedAt: '2026-10-01',
    );

Payment payment(
  int id, {
  double amount = 59.9,
  String status = 'Paid',
  String paidAt = '2026-10-01T10:00:00',
  String currency = 'PEN',
}) => Payment(
  id: id,
  amount: amount,
  currency: currency,
  provider: 'Stripe',
  status: status,
  paidAt: paidAt,
);

/// A repository whose answers each test sets; a failure is an [AppError] to throw instead.
class FakeSubscriptionsRepository implements SubscriptionsRepository {
  List<Plan> planList = [];
  Subscription? active;
  List<Payment> paymentList = [];
  CheckoutSession session = const CheckoutSession(
    sessionId: 'cs_test_1',
    checkoutUrl: 'https://checkout.stripe.com/c/pay/cs_test_1',
  );
  AppError? plansError;
  AppError? activeError;
  AppError? paymentsError;
  AppError? checkoutError;

  /// Answers of successive confirmations; the last one repeats.
  List<Object> confirmAnswers = [];
  final List<String> confirmed = [];
  final List<int> checkouts = [];
  int planReads = 0;

  @override
  Future<List<Plan>> plans() async {
    planReads++;
    if (plansError != null) throw AppException(plansError!);
    return planList;
  }

  @override
  Future<Subscription?> activeSubscription(int userId) async {
    if (activeError != null) throw AppException(activeError!);
    return active;
  }

  @override
  Future<List<Payment>> payments(int userId) async {
    if (paymentsError != null) throw AppException(paymentsError!);
    return paymentList;
  }

  @override
  Future<CheckoutSession> startCheckout(int planId) async {
    checkouts.add(planId);
    if (checkoutError != null) throw AppException(checkoutError!);
    return session;
  }

  @override
  Future<CheckoutResult> confirmCheckout(String sessionId) async {
    confirmed.add(sessionId);
    final index = confirmed.length > confirmAnswers.length
        ? confirmAnswers.length - 1
        : confirmed.length - 1;
    final answer = confirmAnswers[index];
    if (answer is AppError) throw AppException(answer);
    return answer as CheckoutResult;
  }
}

class FakeCheckoutLauncher implements CheckoutLauncher {
  bool available = true;
  final List<Uri> opened = [];

  @override
  Future<bool> open(Uri url) async {
    opened.add(url);
    return available;
  }
}

class FakeDeepLinks implements DeepLinkSource {
  final controller = StreamController<String>.broadcast();

  @override
  Stream<String> get links => controller.stream;

  void send(String link) => controller.add(link);
}

class SubscriptionsHarness {
  SubscriptionsHarness._(
    this.repository,
    this.launcher,
    this.links,
    this.router,
  );

  final FakeSubscriptionsRepository repository;
  final FakeCheckoutLauncher launcher;
  final FakeDeepLinks links;
  final GoRouter router;

  /// Location of the screen on top, with its query; a pushed screen is not the router's own location.
  String get location {
    final configuration = router.routerDelegate.currentConfiguration;
    final top = configuration.last;
    return top is ImperativeRouteMatch
        ? top.matches.uri.toString()
        : configuration.uri.toString();
  }
}

/// The subscriptions routes in a real router, over fake services, starting at [start].
Future<SubscriptionsHarness> pumpSubscriptions(
  WidgetTester tester, {
  required FakeSubscriptionsRepository repository,
  String start = SubscriptionsPaths.subscriptions,
  Locale locale = const Locale('en'),
  UserSessionKind user = UserSessionKind.rancher,
}) async {
  tester.view.physicalSize = const Size(420, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final launcher = FakeCheckoutLauncher();
  final links = FakeDeepLinks();
  addTearDown(links.controller.close);
  final router = GoRouter(
    initialLocation: '/more',
    routes: [
      GoRoute(
        path: '/more',
        builder: (context, state) => Scaffold(
          appBar: AppBar(title: const Text('More tab')),
          body: const Text('More tab body'),
        ),
      ),
      ...subscriptionsRoutes,
    ],
  );
  addTearDown(router.dispose);
  final session = user == UserSessionKind.rancher
      ? rancherSession
      : veterinarianSession;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionControllerProvider.overrideWith(
          () => SignedInSessionController(session),
        ),
        subscriptionsRepositoryProvider.overrideWithValue(repository),
        checkoutLauncherProvider.overrideWithValue(launcher),
        deepLinkSourceProvider.overrideWithValue(links),
      ],
      child: MaterialApp.router(
        theme: buildAniTecTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (start != '/more') {
    router.push(start);
    await tester.pumpAndSettle();
  }
  return SubscriptionsHarness._(repository, launcher, links, router);
}

enum UserSessionKind { rancher, veterinarian }
