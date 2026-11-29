import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/l10n/app_localizations_en.dart';
import 'package:anitec_flutter/subscriptions/domain/subscriptions.dart';
import 'package:anitec_flutter/subscriptions/subscriptions_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'subscriptions_support.dart';

final _en = AppLocalizationsEn();

const _successLink = 'anitec://subscriptions/success?session_id=cs_test_1';

CheckoutResult _confirmed({int planId = 2}) => CheckoutResult(
  subscription: subscription(planId: planId),
  payment: payment(9),
);

FakeSubscriptionsRepository _repo() => FakeSubscriptionsRepository()
  ..planList = [plan(1, 'Ganadero Basico', 20), plan(2, 'Ganadero Plus', 60)]
  ..confirmAnswers = [_confirmed()];

void main() {
  group('the link of a paid checkout', () {
    testWidgets('confirms the payment with the server and shows the plan', (
      tester,
    ) async {
      final repository = _repo();
      final harness = await pumpSubscriptions(tester, repository: repository);

      harness.links.send(_successLink);
      await tester.pumpAndSettle();

      expect(repository.confirmed, ['cs_test_1']);
      expect(harness.location, startsWith(SubscriptionsPaths.result));
      expect(find.text(_en.subscriptionsResultSuccess), findsOneWidget);
      expect(
        find.text(_en.subscriptionsResultSuccessBody('Ganadero Plus')),
        findsOneWidget,
      );
    });

    testWidgets('Back to subscriptions shows the new plan, read again', (
      tester,
    ) async {
      final repository = _repo();
      final harness = await pumpSubscriptions(tester, repository: repository);
      expect(find.text(_en.subscriptionsNone), findsOneWidget);
      final readsBefore = repository.planReads;

      // The server has the subscription by the time the user comes back.
      repository.active = subscription(planId: 2);
      harness.links.send(_successLink);
      await tester.pumpAndSettle();
      await tester.tap(find.text(_en.subscriptionsResultDone));
      await tester.pumpAndSettle();

      expect(harness.location, SubscriptionsPaths.subscriptions);
      expect(repository.planReads, greaterThan(readsBefore));
      expect(find.text(_en.subscriptionsCurrentPlanTag), findsOneWidget);
      expect(find.text(_en.subscriptionsNone), findsNothing);
      // One screen of subscriptions: the back arrow goes to the screen that opened it.
      harness.router.pop();
      await tester.pumpAndSettle();
      expect(find.text('More tab body'), findsOneWidget);
    });

    testWidgets('is shown once even if the link arrives twice', (tester) async {
      final repository = _repo();
      final harness = await pumpSubscriptions(tester, repository: repository);

      harness.links.send(_successLink);
      await tester.pumpAndSettle();
      await tester.tap(find.text(_en.subscriptionsResultDone));
      await tester.pumpAndSettle();

      expect(repository.confirmed, hasLength(1));
      expect(find.text(_en.subscriptionsResultSuccess), findsNothing);
    });

    testWidgets('an unpaid checkout (400) can be tried again', (tester) async {
      final repository = _repo()
        ..confirmAnswers = [const ValidationError(), _confirmed()];
      final harness = await pumpSubscriptions(tester, repository: repository);

      harness.links.send(_successLink);
      await tester.pumpAndSettle();
      expect(find.text(_en.subscriptionsResultNotCompleted), findsOneWidget);

      await tester.tap(find.text(_en.subscriptionsResultRetry));
      await tester.pumpAndSettle();

      expect(repository.confirmed, ['cs_test_1', 'cs_test_1']);
      expect(find.text(_en.subscriptionsResultSuccess), findsOneWidget);
    });

    testWidgets('without a connection shows the localized error and a retry', (
      tester,
    ) async {
      final repository = _repo()
        ..confirmAnswers = [const NetworkError(), _confirmed()];
      final harness = await pumpSubscriptions(tester, repository: repository);

      harness.links.send(_successLink);
      await tester.pumpAndSettle();
      expect(find.text(_en.errorNetwork), findsOneWidget);

      await tester.tap(find.text(_en.subscriptionsResultRetry));
      await tester.pumpAndSettle();
      expect(find.text(_en.subscriptionsResultSuccess), findsOneWidget);
    });

    testWidgets('the plan name is left out when the plans cannot be read', (
      tester,
    ) async {
      final repository = _repo();
      final harness = await pumpSubscriptions(tester, repository: repository);
      repository.plansError = const NetworkError();

      harness.links.send(_successLink);
      await tester.pumpAndSettle();

      expect(find.text(_en.subscriptionsResultSuccess), findsOneWidget);
      expect(
        find.text(_en.subscriptionsResultSuccessBodyGeneric),
        findsOneWidget,
      );
    });

    testWidgets('without a usable session id nothing is confirmed', (
      tester,
    ) async {
      final repository = _repo();
      final harness = await pumpSubscriptions(tester, repository: repository);

      harness.links.send('anitec://subscriptions/success?session_id=../evil');
      await tester.pumpAndSettle();

      expect(repository.confirmed, isEmpty);
      expect(find.text(_en.subscriptionsResultMissing), findsOneWidget);
      expect(find.text(_en.subscriptionsResultRetry), findsNothing);
    });
  });

  group('other links', () {
    testWidgets('the cancel link says nothing was charged', (tester) async {
      final repository = _repo();
      final harness = await pumpSubscriptions(tester, repository: repository);

      harness.links.send('anitec://subscriptions/cancel');
      await tester.pumpAndSettle();

      expect(repository.confirmed, isEmpty);
      expect(find.text(_en.subscriptionsResultCancelled), findsOneWidget);
      expect(find.text(_en.subscriptionsResultCancelledBody), findsOneWidget);
    });

    testWidgets('a link that is not a checkout return is ignored', (
      tester,
    ) async {
      final repository = _repo();
      final harness = await pumpSubscriptions(tester, repository: repository);

      harness.links.send('https://evil.test/subscriptions/success');
      harness.links.send('anitec://animals/1');
      await tester.pumpAndSettle();

      expect(harness.location, SubscriptionsPaths.subscriptions);
      expect(repository.confirmed, isEmpty);
    });
  });

  group('the result opened without the plans screen below', () {
    testWidgets('Back to subscriptions replaces it with the plans screen', (
      tester,
    ) async {
      final repository = _repo();
      final harness = await pumpSubscriptions(
        tester,
        repository: repository,
        start: SubscriptionsPaths.resultFor(const CheckoutCancelled()),
      );
      expect(find.text(_en.subscriptionsResultCancelled), findsOneWidget);

      await tester.tap(find.text(_en.subscriptionsResultDone));
      await tester.pumpAndSettle();

      expect(harness.location, SubscriptionsPaths.subscriptions);
      expect(find.text(_en.subscriptionsPlans), findsOneWidget);
      harness.router.pop();
      await tester.pumpAndSettle();
      expect(find.text('More tab body'), findsOneWidget);
    });

    testWidgets('a result location with a bad id confirms nothing', (
      tester,
    ) async {
      final repository = _repo();
      await pumpSubscriptions(
        tester,
        repository: repository,
        start: '${SubscriptionsPaths.result}?session_id=%2F..%2Fx',
      );

      expect(repository.confirmed, isEmpty);
      expect(find.text(_en.subscriptionsResultMissing), findsOneWidget);
    });
  });

  testWidgets('texts of the result follow the language', (tester) async {
    await pumpSubscriptions(
      tester,
      repository: _repo(),
      locale: const Locale('es'),
      start: SubscriptionsPaths.resultFor(const CheckoutCancelled()),
    );

    expect(find.text('Pago cancelado'), findsOneWidget);
    expect(find.text('No se te cobró nada.'), findsOneWidget);
    expect(find.text('Volver a suscripciones'), findsOneWidget);
  });
}
