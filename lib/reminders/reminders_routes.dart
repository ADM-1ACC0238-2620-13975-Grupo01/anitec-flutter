// Feature context: the reminders row of the "More" tab.

import '../app/more/more_entry.dart';
import 'presentation/reminder_settings_tile.dart';

/// Rows the reminders add to the "More" tab; the activities module lists them with its own.
final List<MoreEntry> remindersMoreEntries = <MoreEntry>[
  MoreEntry(
    id: 'reminders',
    order: 40,
    builder: (context, ref) => const ReminderSettingsTile(),
  ),
];
