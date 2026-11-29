// Feature context: dialog that resolves an edit conflict (US-032).

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../i18n/field_labels.dart';
import '../network/app_error.dart';

/// What the user decided about an edit the server refused because the record changed.
enum ConflictChoice {
  /// Send the edit again, based on the version the server holds now.
  keepMine,

  /// Drop the edit and keep what the server has; the cache already holds it.
  useServer,
}

/// Shows what differs between the user's edit and the server's copy and asks which one to keep.
/// Returns null when the user cancels, so the form stays open with their edit.
///
/// Typical use in a form: catch the `AppException`, and when its error is an [OutOfDateError], show
/// this dialog. On [ConflictChoice.keepMine], save again with `error.currentVersion`; on
/// [ConflictChoice.useServer], close the form.
Future<ConflictChoice?> showSaveConflictDialog(
  BuildContext context,
  OutOfDateError error,
) => showDialog<ConflictChoice>(
  context: context,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(l10n.conflictTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(l10n.conflictBody),
            for (final difference in error.differences)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fieldLabel(l10n, difference.key),
                    style: theme.textTheme.labelLarge,
                  ),
                  Text('${l10n.conflictMine}: ${difference.mine}'),
                  Text('${l10n.conflictServer}: ${difference.server}'),
                ],
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, ConflictChoice.useServer),
          child: Text(l10n.conflictUseServer),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, ConflictChoice.keepMine),
          child: Text(l10n.conflictKeepMine),
        ),
      ],
    );
  },
);
