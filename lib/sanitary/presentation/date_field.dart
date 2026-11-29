// Feature context: date picker field shared by the health and activity forms.

import 'package:flutter/material.dart';

import '../../core/util/iso_date.dart';

/// The `yyyy-MM-dd` text the API uses for [day].
String isoDay(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

/// A field that shows an API date (`yyyy-MM-dd`) and opens the calendar on tap. With [clearable] a
/// button empties it, for optional dates.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.chooseTooltip,
    this.clearTooltip,
    this.errorText,
    this.startAt = '',
  });

  final String label;

  /// Current value; empty when there is none.
  final String value;
  final ValueChanged<String> onChanged;

  /// Tooltip of the calendar button, also the accessible name of the field's action.
  final String chooseTooltip;

  /// When given, an empty-the-field button with this tooltip is shown while there is a value.
  final String? clearTooltip;
  final String? errorText;

  /// Day the calendar opens on while there is no value; today when empty or not a date.
  final String startAt;

  Future<void> _pick(BuildContext context) async {
    final first = DateTime(2000);
    final last = DateTime(2100);
    var initial = parseApiDay(value) ?? parseApiDay(startAt) ?? DateTime.now();
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) onChanged(isoDay(picked));
  }

  @override
  Widget build(BuildContext context) {
    final clear = clearTooltip;
    return InkWell(
      onTap: () => _pick(context),
      child: InputDecorator(
        isEmpty: value.isEmpty,
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (clear != null && value.isNotEmpty)
                IconButton(
                  tooltip: clear,
                  icon: const Icon(Icons.clear),
                  onPressed: () => onChanged(''),
                ),
              IconButton(
                tooltip: chooseTooltip,
                icon: const Icon(Icons.calendar_today_outlined),
                onPressed: () => _pick(context),
              ),
            ],
          ),
        ),
        child: Text(value),
      ),
    );
  }
}
