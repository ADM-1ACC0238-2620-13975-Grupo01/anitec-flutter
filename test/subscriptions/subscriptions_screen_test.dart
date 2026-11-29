import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/l10n/app_localizations_en.dart';
import 'package:anitec_flutter/subscriptions/domain/subscriptions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'subscriptions_support.dart';

final _en = AppLocalizationsEn();

FakeSubscriptionsRepository _repo() =>
    FakeSubscriptionsRepository()
      ..planList = [
        plan(3, 'Ganadero Pro', 120, maxAnimals: 500),
        plan(2, 'Ganadero Plus', 59.9),
        plan(1, 'Ganadero Basico', 20, maxAnimals: 1),
        plan(4, 'Veterinario Clinica', 80, maxAnimals: 300),
        plan(5, 'Ganadero Retirado', 10, active: false),
      ];

void main() {
  group('plans', () {
    testWidgets('a rancher sees the rancher plans, cheapest first', (
      tester,
    ) async {
      await pumpSubscriptions(tester, repository: _repo());

      expect(find.text(_en.subscriptionsNone), findsOneWidget);
      expect(find.text('Ganadero Basico'), findsOneWidget);
      expect(find.text('Ganadero Plus'), findsOneWidget);
      expect(find.text('Ganadero Pro'), findsOneWidget);
      expect(find.text('Veterinario Clinica'), findsNothing);
      expect(find.text('Ganadero Retirado'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Ganadero Basico')).dy,
        lessThan(tester.getTopLeft(find.text('Ganadero Plus')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Ganadero Plus')).dy,
        lessThan(tester.getTopLeft(find.text('Ganadero Pro')).dy),
      );
      expect(find.text('S/ 20.00 per month · Animal limit: 1'), findsOneWidget);
      expect(
        find.text('S/ 59.90 per month · Animal limit: 50'),
        findsOneWidget,
      );
      expect(find.text(_en.subscriptionsSubscribe), findsNWidgets(3));
      expect(find.text(_en.subscriptionsCheckoutNote), findsOneWidget);
    });

    testWidgets('a veterinarian sees the veterinarian plans', (tester) async {
      await pumpSubscriptions(
        tester,
        repository: _repo(),
        user: UserSessionKind.veterinarian,
      );

      expect(find.text('Veterinario Clinica'), findsOneWidget);
      expect(find.text('Ganadero Plus'), findsNothing);
    });

    testWidgets('no plans shows the empty message', (tester) async {
      await pumpSubscriptions(
        tester,
        repository: FakeSubscriptionsRepository(),
      );

      expect(find.text(_en.subscriptionsPlansEmpty), findsOneWidget);
      expect(find.text(_en.subscriptionsPaymentsEmpty), findsOneWidget);
    });

    testWidgets(
      'the active plan is shown as current, the rest can be switched to',
      (tester) async {
        final repository = _repo()..active = subscription(planId: 2);
        await pumpSubscriptions(tester, repository: repository);

        expect(find.text(_en.subscriptionsNone), findsNothing);
        // The name is in the current plan card and in the plan list.
        expect(find.text('Ganadero Plus'), findsNWidgets(2));
        expect(find.text(_en.subscriptionsStatusActive), findsOneWidget);
        expect(find.text('Since 2026-10-01'), findsOneWidget);
        expect(find.text(_en.subscriptionsCurrentPlanTag), findsOneWidget);
        expect(find.text(_en.subscriptionsSwitch), findsNWidgets(2));
        expect(find.text(_en.subscriptionsSubscribe), findsNothing);
      },
    );

    testWidgets('a subscription that is not active counts as none', (
      tester,
    ) async {
      final repository = _repo()
        ..active = subscription(planId: 2, status: 'Cancelled');
      await pumpSubscriptions(tester, repository: repository);

      expect(find.text(_en.subscriptionsNone), findsOneWidget);
      expect(find.text(_en.subscriptionsCurrentPlanTag), findsNothing);
      expect(find.text(_en.subscriptionsSubscribe), findsNWidgets(3));
    });

    testWidgets('texts follow the language', (tester) async {
      await pumpSubscriptions(
        tester,
        repository: _repo(),
        locale: const Locale('es'),
      );

      expect(find.text('Suscripciones'), findsOneWidget);
      expect(
        find.text('Aún no tienes un plan activo. Elige uno abajo.'),
        findsOneWidget,
      );
      expect(
        find.text('S/ 20,00 al mes · Límite de animales: 1'),
        findsOneWidget,
      );
      expect(find.text('Suscribirme'), findsNWidgets(3));
    });
  });

  group('payments', () {
    testWidgets('come newest first with a label, never the raw status', (
      tester,
    ) async {
      final repository = _repo()
        ..paymentList = [
          payment(
            2,
            amount: 120,
            status: 'Paid',
            paidAt: '2026-10-20T15:30:00',
          ),
          payment(1, amount: 20, status: 'requires_action'),
          payment(3, amount: 5, status: 'Refunded', currency: 'USD'),
        ];
      await pumpSubscriptions(tester, repository: repository);

      expect(find.text('S/ 120.00'), findsOneWidget);
      expect(find.text('2026-10-20 15:30'), findsOneWidget);
      expect(find.text(_en.subscriptionsPaymentPaid), findsOneWidget);
      expect(find.text(_en.subscriptionsPaymentOther), findsOneWidget);
      expect(find.text('requires_action'), findsNothing);
      expect(find.text('USD 5.00'), findsOneWidget);
      expect(find.text(_en.subscriptionsPaymentRefunded), findsOneWidget);
      expect(find.text(_en.subscriptionsPaymentsEmpty), findsNothing);
    });
  });

  group('load failures', () {
    testWidgets('are reported with a localized message and keep the screen', (
      tester,
    ) async {
      final repository = _repo()..paymentsError = const NetworkError();
      await pumpSubscriptions(tester, repository: repository);

      expect(find.text(_en.errorNetwork), findsOneWidget);
      expect(find.text('Ganadero Plus'), findsOneWidget);
    });

    testWidgets('a failed read of the subscription keeps no wrong state', (
      tester,
    ) async {
      final repository = _repo()..activeError = const ServerError(500);
      await pumpSubscriptions(tester, repository: repository);

      expect(find.text(_en.errorServer), findsOneWidget);
      expect(find.text(_en.subscriptionsNone), findsOneWidget);
    });
  });

  group('start a checkout', () {
    testWidgets('opens the Stripe page in the browser', (tester) async {
      final repository = _repo();
      final harness = await pumpSubscriptions(tester, repository: repository);

      await tester.tap(
        find.widgetWithText(FilledButton, _en.subscriptionsSubscribe).at(1),
      );
      await tester.pumpAndSettle();

      expect(repository.checkouts, [2]);
      expect(harness.launcher.opened, [
        Uri.parse('https://checkout.stripe.com/c/pay/cs_test_1'),
      ]);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('never opens an address that is not https', (tester) async {
      final repository = _repo()
        ..session = const CheckoutSession(
          sessionId: 'cs_test_1',
          checkoutUrl: 'http://evil.test/pay',
        );
      final harness = await pumpSubscriptions(tester, repository: repository);

      await tester.tap(
        find.widgetWithText(FilledButton, _en.subscriptionsSubscribe).first,
      );
      await tester.pumpAndSettle();

      expect(harness.launcher.opened, isEmpty);
      expect(find.text(_en.errorUnknown), findsOneWidget);
    });

    testWidgets('says so when the device has no browser', (tester) async {
      final harness = await pumpSubscriptions(tester, repository: _repo());
      harness.launcher.available = false;

      await tester.tap(
        find.widgetWithText(FilledButton, _en.subscriptionsSubscribe).first,
      );
      await tester.pumpAndSettle();

      expect(find.text(_en.subscriptionsNoBrowser), findsOneWidget);
    });

    testWidgets('a failure of the server shows its localized message', (
      tester,
    ) async {
      final repository = _repo()..checkoutError = const NetworkError();
      final harness = await pumpSubscriptions(tester, repository: repository);

      await tester.tap(
        find.widgetWithText(FilledButton, _en.subscriptionsSubscribe).first,
      );
      await tester.pumpAndSettle();

      expect(harness.launcher.opened, isEmpty);
      expect(find.text(_en.errorNetwork), findsOneWidget);
    });

    testWidgets('switching plan uses the switch label', (tester) async {
      final repository = _repo()..active = subscription(planId: 2);
      final harness = await pumpSubscriptions(tester, repository: repository);

      await tester.tap(
        find.widgetWithText(FilledButton, _en.subscriptionsSwitch).first,
      );
      await tester.pumpAndSettle();

      expect(repository.checkouts, [1]);
      expect(harness.launcher.opened, hasLength(1));
    });
  });
}
