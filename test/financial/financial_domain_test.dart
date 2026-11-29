import 'package:anitec_flutter/financial/domain/financial_record.dart';
import 'package:flutter_test/flutter_test.dart';

FinancialRecord record(
  int id,
  String type,
  double amount, {
  String category = FinancialCategories.milkSale,
  String date = '2026-10-10',
}) => FinancialRecord(
  id: id,
  ownerId: 7,
  type: type,
  category: category,
  amount: amount,
  date: date,
);

void main() {
  group('summarize', () {
    test('adds income and expenses apart and gives the balance', () {
      final summary = FinancialScope.summarize([
        record(1, FinancialTypes.income, 1250.5),
        record(2, FinancialTypes.expense, 300.25),
        record(3, FinancialTypes.income, 10),
      ]);

      expect(summary.income, 1260.5);
      expect(summary.expenses, 300.25);
      expect(summary.balance, 960.25);
    });

    test('does not drift with decimals that doubles cannot hold', () {
      final summary = FinancialScope.summarize([
        for (var i = 0; i < 10; i++) record(i, FinancialTypes.income, 0.1),
        record(99, FinancialTypes.expense, 0.3),
      ]);

      // 0.1 ten times is 0.9999999999999999 in doubles.
      expect(summary.income, 1.0);
      expect(summary.balance, 0.7);
    });

    test(
      'recognises the type ignoring case and counts unknown types nowhere',
      () {
        final summary = FinancialScope.summarize([
          record(1, 'ingreso', 5),
          record(2, 'EGRESO', 2),
          record(3, 'Otro', 100),
        ]);

        expect(summary.income, 5);
        expect(summary.expenses, 2);
      },
    );

    test('is empty for no records', () {
      final summary = FinancialScope.summarize(const []);

      expect(summary.income, 0);
      expect(summary.balance, 0);
    });
  });

  group('amounts', () {
    test('a valid amount is positive with at most two decimals', () {
      expect(FinancialScope.isValidAmount(12.34), isTrue);
      expect(FinancialScope.isValidAmount(0.01), isTrue);
      expect(FinancialScope.isValidAmount(1000), isTrue);
      expect(FinancialScope.isValidAmount(0), isFalse);
      expect(FinancialScope.isValidAmount(-5), isFalse);
      expect(FinancialScope.isValidAmount(1.234), isFalse);
      expect(FinancialScope.isValidAmount(double.nan), isFalse);
      expect(FinancialScope.isValidAmount(double.infinity), isFalse);
    });

    test('parseAmount accepts a decimal comma and rejects text', () {
      expect(parseAmount('12,5'), 12.5);
      expect(parseAmount(' 1250.50 '), 1250.5);
      expect(parseAmount('abc'), isNull);
      expect(parseAmount(''), isNull);
      expect(parseAmount('Infinity'), isNull);
    });

    test('amountToInput drops the trailing zeros', () {
      expect(amountToInput(1250.5), '1250.5');
      expect(amountToInput(100), '100');
      expect(amountToInput(0.05), '0.05');
      expect(amountToInput(1000), '1000');
      expect(parseAmount(amountToInput(300.25)), 300.25);
    });
  });

  group('FinancialFilter', () {
    final records = [
      record(1, FinancialTypes.income, 10, date: '2026-10-20'),
      record(
        2,
        FinancialTypes.expense,
        5,
        category: FinancialCategories.feed,
        date: '2026-10-10',
      ),
      record(
        3,
        FinancialTypes.expense,
        7,
        category: FinancialCategories.transport,
        date: '2026-09-30T08:00:00',
      ),
    ];

    List<int> ids(FinancialFilter filter) => [
      for (final r in filter.apply(records)) r.id,
    ];

    test('without fields it keeps everything', () {
      expect(const FinancialFilter().isActive, isFalse);
      expect(ids(const FinancialFilter()), [1, 2, 3]);
    });

    test('filters by type, by category and by both', () {
      expect(ids(const FinancialFilter(type: FinancialTypes.expense)), [2, 3]);
      expect(ids(const FinancialFilter(category: FinancialCategories.feed)), [
        2,
      ]);
      expect(
        ids(
          const FinancialFilter(
            type: FinancialTypes.income,
            category: FinancialCategories.feed,
          ),
        ),
        isEmpty,
      );
    });

    test('the date range includes both ends and ignores a time of day', () {
      expect(ids(const FinancialFilter(from: '2026-10-10')), [1, 2]);
      expect(ids(const FinancialFilter(to: '2026-09-30')), [3]);
      expect(ids(const FinancialFilter(from: '2026-10-10', to: '2026-10-20')), [
        1,
        2,
      ]);
    });

    test('totals of a filtered list cover only what passes the filter', () {
      final filtered = const FinancialFilter(type: FinancialTypes.expense)
          .apply(records);

      final summary = FinancialScope.summarize(filtered);

      expect(summary.income, 0);
      expect(summary.expenses, 12);
    });

    test('copyWith clears one field without touching the others', () {
      const filter = FinancialFilter(
        type: FinancialTypes.income,
        category: FinancialCategories.feed,
        from: '2026-01-01',
        to: '2026-02-01',
      );

      final cleared = filter.copyWith(clearType: true);
      expect(cleared.type, isNull);
      expect(cleared.category, FinancialCategories.feed);
      expect(filter.copyWith(clearDates: true).from, isNull);
    });
  });

  test('a draft sends every field, with the description trimmed', () {
    const draft = FinancialDraft(
      ownerId: 7,
      type: FinancialTypes.income,
      category: FinancialCategories.milkSale,
      amount: 12.5,
      date: '2026-10-23',
      description: '  Weekly milk  ',
    );

    expect(draft.toJson(), {
      'ownerId': 7,
      'type': 'Ingreso',
      'category': 'Venta de leche',
      'amount': 12.5,
      'date': '2026-10-23',
      'description': 'Weekly milk',
    });
  });
}
