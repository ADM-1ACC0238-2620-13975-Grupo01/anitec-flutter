// Feature context: texts of the subscriptions screens built from API values.

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../core/designsystem/status_colors.dart';
import '../../core/i18n/error_messages.dart';
import '../../l10n/app_localizations.dart';
import '../domain/subscriptions.dart';
import 'subscriptions_controller.dart';

/// Amount with its currency: soles (`S/`) unless the payment names another currency.
String formatPrice(
  BuildContext context,
  double amount, [
  String currency = '',
]) {
  final number = NumberFormat(
    '#,##0.00',
    Localizations.localeOf(context).toString(),
  ).format(amount);
  final code = currency.trim().toUpperCase();
  return code.isEmpty || code == 'PEN' ? 'S/ $number' : '$code $number';
}

/// `2026-10-20T15:30:00` as `2026-10-20 15:30`; other text is returned untouched.
String formatPaidAt(String value) => value.length >= 16 && value[10] == 'T'
    ? value.substring(0, 16).replaceFirst('T', ' ')
    : value;

String paymentStatusLabel(AppLocalizations l10n, PaymentStatus status) =>
    switch (status) {
      PaymentStatus.paid => l10n.subscriptionsPaymentPaid,
      PaymentStatus.pending => l10n.subscriptionsPaymentPending,
      PaymentStatus.failed => l10n.subscriptionsPaymentFailed,
      PaymentStatus.refunded => l10n.subscriptionsPaymentRefunded,
      PaymentStatus.other => l10n.subscriptionsPaymentOther,
    };

Severity paymentStatusSeverity(PaymentStatus status) => switch (status) {
  PaymentStatus.paid => Severity.success,
  PaymentStatus.failed => Severity.danger,
  PaymentStatus.refunded => Severity.info,
  PaymentStatus.pending || PaymentStatus.other => Severity.warn,
};

String noticeMessage(AppLocalizations l10n, SubscriptionsNotice notice) =>
    switch (notice) {
      SubscriptionsFailure(:final error) => appErrorMessage(l10n, error),
      NoBrowserNotice() => l10n.subscriptionsNoBrowser,
    };
