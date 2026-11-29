import 'package:anitec_flutter/subscriptions/domain/subscriptions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CheckoutReturn? parse(String? link) => CheckoutReturnParser.parse(link);

  group('success link', () {
    test('carries the session id', () {
      expect(
        parse('anitec://subscriptions/success?session_id=cs_test_a1B2c3'),
        const CheckoutSucceeded('cs_test_a1B2c3'),
      );
    });

    test('ignores case of scheme and host and a trailing slash', () {
      expect(
        parse('ANITEC://Subscriptions/success/?session_id=cs_live_9'),
        const CheckoutSucceeded('cs_live_9'),
      );
    });

    test('finds the session id among other parameters', () {
      expect(
        parse('anitec://subscriptions/success?x=1&session_id=cs_1&y=2'),
        const CheckoutSucceeded('cs_1'),
      );
    });

    test('uses the first session id only', () {
      expect(
        parse('anitec://subscriptions/success?session_id=cs_1&session_id=cs_2'),
        const CheckoutSucceeded('cs_1'),
      );
    });

    test('without a session id is still a success, with no id', () {
      expect(
        parse('anitec://subscriptions/success'),
        const CheckoutSucceeded(null),
      );
      expect(
        parse('anitec://subscriptions/success?session_id'),
        const CheckoutSucceeded(null),
      );
      expect(
        parse('anitec://subscriptions/success?session_id='),
        const CheckoutSucceeded(null),
      );
    });

    test('drops a session id with unexpected characters', () {
      for (final bad in [
        'cs test',
        'cs-test',
        'cs.test',
        'cs%2Ftest',
        '../admin',
        '<script>',
        'cs_1/../../x',
        'cs_1;drop',
        'ñandú',
        'a' * 201,
      ]) {
        expect(
          parse('anitec://subscriptions/success?session_id=$bad'),
          const CheckoutSucceeded(null),
          reason: bad,
        );
      }
    });

    test('accepts the longest valid id', () {
      final id = 'a' * 200;
      expect(
        parse('anitec://subscriptions/success?session_id=$id'),
        CheckoutSucceeded(id),
      );
    });
  });

  test('cancel link', () {
    expect(parse('anitec://subscriptions/cancel'), const CheckoutCancelled());
    expect(parse('anitec://subscriptions/cancel/'), const CheckoutCancelled());
    expect(
      parse('anitec://subscriptions/cancel?session_id=cs_1'),
      const CheckoutCancelled(),
    );
  });

  test('links that are not trusted give null', () {
    for (final link in [
      null,
      '',
      '   ',
      'not a link',
      'https://subscriptions/success?session_id=cs_1',
      'http://anitec/subscriptions/success',
      'anitec://other/success?session_id=cs_1',
      'anitec://subscriptions/other',
      'anitec://subscriptions',
      'anitec://subscriptions/',
      'anitec://subscriptions/success/extra',
      'anitec://evil@subscriptions/success?session_id=cs_1',
      'anitec://subscriptions:8080/success?session_id=cs_1',
      'anitec:subscriptions/success',
      'anitec://subscriptions.evil.com/success',
    ]) {
      expect(parse(link), isNull, reason: '$link');
    }
  });

  test('two returns with the same id are equal', () {
    expect(const CheckoutSucceeded('a'), const CheckoutSucceeded('a'));
    expect(
      const CheckoutSucceeded('a') == const CheckoutSucceeded('b'),
      isFalse,
    );
    expect(const CheckoutCancelled(), const CheckoutCancelled());
  });
}
