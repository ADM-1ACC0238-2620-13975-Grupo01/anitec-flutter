// Feature context: labels and colors of the state of a veterinarian's request.

import '../../core/designsystem/status_colors.dart';
import '../../l10n/app_localizations.dart';
import '../domain/consent.dart';

/// Localized label of the state of a request; the API text is never shown.
String linkStatusLabel(AppLocalizations l10n, LinkStatus status) =>
    switch (status) {
      LinkStatus.pending => l10n.consentStatusPending,
      LinkStatus.accepted => l10n.consentStatusAccepted,
      LinkStatus.rejected => l10n.consentStatusRejected,
      LinkStatus.revoked => l10n.consentStatusRevoked,
      LinkStatus.unknown => l10n.consentStatusClosed,
    };

/// Pending is amber, access is green, anything closed is neutral.
Severity linkStatusSeverity(LinkStatus status) => switch (status) {
  LinkStatus.pending => Severity.warn,
  LinkStatus.accepted => Severity.success,
  LinkStatus.rejected ||
  LinkStatus.revoked ||
  LinkStatus.unknown => Severity.neutral,
};
