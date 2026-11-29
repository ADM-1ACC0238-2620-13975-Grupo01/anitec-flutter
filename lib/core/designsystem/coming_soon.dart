// Feature context: placeholder of a section that is not built yet.

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Stand-in for a screen of a module that is still being built. Each module replaces it with the real one.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    super.key,
    this.title,
    this.icon = Icons.construction,
  });

  /// Shown in an app bar with a back button when given; tab screens leave it out.
  final String? title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: title == null ? null : AppBar(title: Text(title!)),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                Icon(icon, size: 40, color: theme.colorScheme.onSurfaceVariant),
                Text(
                  l10n.comingSoon,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
