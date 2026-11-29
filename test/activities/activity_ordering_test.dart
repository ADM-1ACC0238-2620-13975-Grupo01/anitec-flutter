import 'package:anitec_flutter/activities/domain/activity.dart';
import 'package:flutter_test/flutter_test.dart';

Activity activity(int id, String date, {String status = 'Pendiente'}) =>
    Activity(
      id: id,
      ownerId: 7,
      title: 'a$id',
      type: ActivityTypes.health,
      date: date,
      priority: ActivityPriorities.low,
      status: status,
    );

void main() {
  final today = DateTime(2026, 10, 23);

  test(
    'upcoming activities come first, soonest first; the rest, newest first',
    () {
      final sorted = sortedForDisplay([
        activity(1, '2026-10-01'),
        activity(2, '2026-11-05'),
        activity(3, '2026-10-23'),
        activity(4, '2026-11-01', status: 'Completado'),
        activity(5, '2026-09-01', status: 'Cancelado'),
      ], today);

      expect(sorted.map((a) => a.id), [3, 2, 4, 1, 5]);
    },
  );

  test('each filter keeps the matching activities, whatever the case', () {
    final list = [
      activity(1, '2026-10-25'),
      activity(2, '2026-10-25', status: 'completado'),
      activity(3, '2026-10-25', status: 'CANCELADO'),
      activity(4, '2026-10-25', status: 'Programado'),
    ];

    List<int> ids(ActivityFilter filter) => [
      for (final a in list)
        if (filter.matches(a)) a.id,
    ];

    expect(ids(ActivityFilter.all), [1, 2, 3, 4]);
    expect(ids(ActivityFilter.open), [1, 4]);
    expect(ids(ActivityFilter.attended), [2]);
    expect(ids(ActivityFilter.cancelled), [3]);
  });
}
