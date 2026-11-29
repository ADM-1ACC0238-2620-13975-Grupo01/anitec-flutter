// Feature context: "More" tab with the account, the modules' extra sections, language and sign-out.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/designsystem/components.dart';
import '../../core/i18n/locale_controller.dart';
import '../../core/session/session_controller.dart';
import '../../core/session/user_session.dart';
import '../../core/sync/sync_controller.dart';
import '../../l10n/app_localizations.dart';
import '../router_paths.dart';
import 'more_entries.dart';

/// The last tab: who is signed in, the sections of every module, the language and sign-out.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = switch (ref.watch(sessionControllerProvider)) {
      SignedIn(:final session) => session,
      _ => null,
    };
    final entries =
        allMoreEntries
            .where(
              (entry) => session != null && entry.roles.contains(session.role),
            )
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    final language = ref.watch(languageControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (session != null) _AccountCard(session: session),
            const SizedBox(height: 8),
            for (final entry in entries) entry.builder(context, ref),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.translate),
              title: Text(l10n.moreLanguage),
              // Under the title, not as the trailing widget: with large text the two options would
              // take the whole width of the row.
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SegmentedButton<AppLanguage>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: AppLanguage.english,
                      label: Text(l10n.languageEnglish),
                    ),
                    ButtonSegment(
                      value: AppLanguage.spanish,
                      label: Text(l10n.languageSpanish),
                    ),
                  ],
                  selected: {language},
                  onSelectionChanged: (selection) => ref
                      .read(languageControllerProvider.notifier)
                      .select(selection.single),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(l10n.menuTerms),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.terms),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(l10n.menuSignOut),
              onTap: () => _signOut(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  /// Signs out, asking first when changes made offline would be lost with the local data.
  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final unsynced = ref.read(syncControllerProvider).unsynced;
    if (unsynced > 0) {
      final l10n = AppLocalizations.of(context);
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.moreSignOutTitle),
          content: Text(l10n.moreSignOutUnsynced(unsynced)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.menuSignOut),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    await ref.read(sessionControllerProvider.notifier).signOut();
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.session});

  final UserSession session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AniTecPanel(
      child: Row(
        spacing: 12,
        children: [
          CircleAvatar(
            child: Text(
              session.fullName.isEmpty
                  ? '?'
                  : session.fullName[0].toUpperCase(),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(session.fullName, style: theme.textTheme.titleMedium),
                Text(
                  [?session.email, session.username].join(' · '),
                  style: theme.textTheme.bodySmall,
                ),
                SectionChip(switch (session.role) {
                  UserRole.rancher => l10n.roleRancher,
                  UserRole.veterinarian => l10n.roleVeterinarian,
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
