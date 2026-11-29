// Feature context: small widgets and helpers shared by the livestock screens.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/i18n/error_messages.dart';
import '../../core/network/app_error.dart';
import '../../core/sync/sync_providers.dart';
import '../../l10n/app_localizations.dart';
import '../domain/media_url.dart';

/// Photo of an animal, or a paw while it loads, when it is missing or broken on the server. It is
/// decorative in lists (the name is always beside it) and described in the record.
class AnimalPhoto extends StatelessWidget {
  const AnimalPhoto({
    super.key,
    required this.imagePath,
    this.size = 56,
    this.aspectRatio,
    this.description,
  });

  /// Path the API gave, relative to the server root.
  final String? imagePath;

  /// Width and height of the square thumbnail.
  final double size;

  /// When set, the photo is as wide as its parent with this width/height ratio instead of a square.
  final double? aspectRatio;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final url = resolveMediaUrl(imagePath, AppConfig.apiBaseUrl);
    final paw = Center(child: Icon(Icons.pets, color: scheme.secondary));
    final child = url == null
        ? paw
        : CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            placeholder: (context, _) => paw,
            errorWidget: (context, _, _) => paw,
          );
    final box = DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(10), child: child),
    );
    final sized = aspectRatio == null
        ? SizedBox.square(dimension: size, child: box)
        : AspectRatio(aspectRatio: aspectRatio!, child: box);
    return Semantics(
      label: description,
      image: description != null,
      excludeSemantics: description == null,
      child: sized,
    );
  }
}

/// Asks to confirm an action; true when the user accepts.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final theme = Theme.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.error,
                  foregroundColor: theme.colorScheme.onError,
                )
              : null,
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Shows [text] in a snack bar of the nearest messenger.
void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Runs an online-only write and reports how it went: [success] when it works, the localized message of
/// the failure when it does not. Returns true on success.
Future<bool> runWrite(
  BuildContext context,
  Future<void> Function() write, {
  String? success,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await write();
  } on AppException catch (e) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, e.error))));
    return false;
  }
  if (success != null) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(success)));
  }
  return true;
}

/// Refreshes every cached module (pull to refresh, and when a list opens). A failure shows its message
/// and leaves the cached data in place.
Future<void> refreshLivestock(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(dataRefresherProvider).refreshAll();
  } on AppException catch (e) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, e.error))));
  }
}
