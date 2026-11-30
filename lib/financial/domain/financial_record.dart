// Financial model normalizes API types for calculations while preserving the original persisted text.

/// An income or an expense of a rancher. Dates are ISO (`yyyy-MM-dd`).
class FinancialRecord {
  const FinancialRecord({
    required this.id,
    required this.ownerId,
    required this.type,
    required this.category,
    required this.amount,
    required this.date,
    this.description = '',
    this.version = 1,
  });

  final int id;
  final int ownerId;

  /// Raw API text; see [FinancialTypes].
  final String type;

  /// Raw API text; see [FinancialCategories].
  final String category;
  final double amount;
  final String date;
  final String description;

  /// Version on the server; an edit sends it as `If-Match`.
  final int version;

  bool get isIncome =>
      type.toLowerCase() == FinancialTypes.income.toLowerCase();

  bool get isExpense =>
      type.toLowerCase() == FinancialTypes.expense.toLowerCase();
}

/// Types of record, in the Spanish text the API stores.
abstract final class FinancialTypes {
  static const income = 'Ingreso';
  static const expense = 'Egreso';
  static const all = [income, expense];
}

/// Categories offered by the apps; the API stores them as free text.
abstract final class FinancialCategories {
  static const milkSale = 'Venta de leche';
  static const cattleSale = 'Venta de ganado';
  static const feed = 'Alimento';
  static const veterinary = 'Veterinaria';
  static const transport = 'Transporte';
  static const other = 'Otros';
  static const all = [milkSale, cattleSale, feed, veterinary, transport, other];
}

/// Values of a record before it is saved; the server assigns the id and the version.
class FinancialDraft {
  const FinancialDraft({
    required this.ownerId,
    required this.type,
    required this.category,
    required this.amount,
    required this.date,
    this.description = '',
  });

  final int ownerId;
  final String type;
  final String category;
  final double amount;

  /// ISO day (`yyyy-MM-dd`).
  final String date;
  final String description;

  /// Body of `POST` and `PUT financial-records`. The server rejects a missing field, so all are sent.
  Map<String, dynamic> toJson() => {
    'ownerId': ownerId,
    'type': type,
    'category': category,
    'amount': amount,
    'date': date,
    'description': description.trim(),
  };
}

/// Reads an amount typed by the user. A decimal comma is accepted. Null when it is not a number.
double? parseAmount(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value != null && value.isFinite ? value : null;
}

/// The amount as text for an edit field, without trailing zeros (`1250.5`, not `1250.50`).
String amountToInput(double amount) {
  final text = amount.toStringAsFixed(2);
  return text.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// Which records the list shows. A null field does not filter.
class FinancialFilter {
  const FinancialFilter({this.type, this.category, this.from, this.to});

  /// One of [FinancialTypes.all].
  final String? type;

  /// One of [FinancialCategories.all].
  final String? category;

  /// First day included (`yyyy-MM-dd`).
  final String? from;

  /// Last day included (`yyyy-MM-dd`).
  final String? to;

  bool get isActive =>
      type != null || category != null || from != null || to != null;

  FinancialFilter copyWith({
    String? type,
    bool clearType = false,
    String? category,
    bool clearCategory = false,
    String? from,
    String? to,
    bool clearDates = false,
  }) => FinancialFilter(
    type: clearType ? null : type ?? this.type,
    category: clearCategory ? null : category ?? this.category,
    from: clearDates ? null : from ?? this.from,
    to: clearDates ? null : to ?? this.to,
  );

  bool matches(FinancialRecord record) {
    if (type != null && record.type.toLowerCase() != type!.toLowerCase()) {
      return false;
    }
    if (category != null &&
        record.category.toLowerCase() != category!.toLowerCase()) {
      return false;
    }
    // ISO days sort as text, and a time after the day is ignored.
    final day = record.date.length >= 10
        ? record.date.substring(0, 10)
        : record.date;
    if (from != null && day.compareTo(from!) < 0) return false;
    if (to != null && day.compareTo(to!) > 0) return false;
    return true;
  }

  List<FinancialRecord> apply(List<FinancialRecord> records) =>
      isActive ? records.where(matches).toList() : records;
}

/// Totals of a list of records.
class FinancialSummary {
  const FinancialSummary({required this.income, required this.expenses});

  final double income;
  final double expenses;

  double get balance => _fromCents(_toCents(income) - _toCents(expenses));
}

/// Client-side rules for financial records.
abstract final class FinancialScope {
  /// The API returns every rancher's records, so the client keeps only the signed-in rancher's.
  static List<FinancialRecord> visible(
    List<FinancialRecord> records,
    int userId,
  ) => records.where((record) => record.ownerId == userId).toList();

  /// Totals are added in cents so that decimals do not drift.
  static FinancialSummary summarize(List<FinancialRecord> records) {
    int total(Iterable<FinancialRecord> selected) =>
        selected.fold(0, (sum, record) => sum + _toCents(record.amount));
    return FinancialSummary(
      income: _fromCents(total(records.where((r) => r.isIncome))),
      expenses: _fromCents(total(records.where((r) => r.isExpense))),
    );
  }

  /// Amounts must be positive and carry at most two decimals.
  static bool isValidAmount(double amount) =>
      amount.isFinite &&
      amount > 0 &&
      (amount * 100 - (amount * 100).round()).abs() < 1e-6;
}

int _toCents(double amount) => (amount * 100).round();

double _fromCents(int cents) => cents / 100;
