// Feature context: the reminders switch of the More tab (TS-009, US-027).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../reminders_providers.dart';

/// A switch for the reminders and, when the system blocks notifications, a message and a way to allow
/// them. The activities stay saved either way. It re-reads the permission when the app comes back.
class ReminderSettingsTile extends ConsumerStatefulWidget {
  const ReminderSettingsTile({super.key});

  @override
  ConsumerState<ReminderSettingsTile> createState() =>
      _ReminderSettingsTileState();
}

class _ReminderSettingsTileState extends ConsumerState<ReminderSettingsTile>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(notificationAllowedProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(reminderBootstrapProvider);
    final l10n = AppLocalizations.of(context);
    final enabled = ref.watch(remindersEnabledProvider);
    final allowed = ref.watch(notificationAllowedProvider);
    final allowedNotifier = ref.read(notificationAllowedProvider.notifier);
    return Column(
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.notifications_active_outlined),
          title: Text(l10n.remindersTitle),
          subtitle: Text(l10n.remindersSubtitle),
          value: enabled,
          onChanged: (value) async {
            await ref.read(remindersEnabledProvider.notifier).set(value);
            if (value && !allowed) await allowedNotifier.turnOn();
          },
        ),
        if (enabled && !allowed)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.remindersBlocked,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: allowedNotifier.turnOn,
                  icon: const Icon(Icons.notifications_active),
                  label: Text(l10n.remindersEnable),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
