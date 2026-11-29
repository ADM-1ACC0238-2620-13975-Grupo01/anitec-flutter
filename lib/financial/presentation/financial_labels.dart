// Feature context: localized labels and amount formatting of the financial records.

import 'package:intl/intl.dart';

import '../../core/designsystem/status_colors.dart';
import '../../l10n/app_localizations.dart';
import '../domain/financial_record.dart';

/// Localized record type; unknown values (the API stores free text) are shown as they are.
String financialTypeLabel(AppLocalizations l10n, String type) =>
    switch (type.toLowerCase()) {
      'ingreso' => l10n.financialTypeIncome,
      'egreso' => l10n.financialTypeExpense,
      _ => type,
    };

/// Localized category; unknown values are shown as they are.
String financialCategoryLabel(AppLocalizations l10n, String category) =>
    switch (category) {
      FinancialCategories.milkSale => l10n.financialCategoryMilk,
      FinancialCategories.cattleSale => l10n.financialCategoryLivestock,
      FinancialCategories.feed => l10n.financialCategoryFeed,
      FinancialCategories.veterinary => l10n.financialCategoryVeterinary,
      FinancialCategories.transport => l10n.financialCategoryTransport,
      FinancialCategories.other => l10n.financialCategoryOther,
      _ => category,
    };

/// Income is green and an expense red.
Severity financialTypeSeverity(FinancialRecord record) =>
    record.isIncome ? Severity.success : Severity.danger;

/// Peruvian soles as the web shows them, e.g. `S/ 1,250.50`; the separators follow the language.
String formatSoles(AppLocalizations l10n, double amount) =>
    l10n.financialCurrencyAmount(
      NumberFormat('#,##0.00', l10n.localeName).format(amount),
    );
