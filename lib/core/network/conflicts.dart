// Conflict adapter: preserves both the local draft and the server copy after an If-Match rejection (US-032).

import 'app_error.dart';

/// Fields the user edits; the others (ids, version, photo path) never appear in a conflict.
const conflictFieldKeys = {
  'tag',
  'name',
  'species',
  'breed',
  'gender',
  'birthDate',
  'weight',
  'status',
  'source',
  'ageRange',
  'type',
  'date',
  'description',
  'veterinarian',
  'diagnosis',
  'treatment',
  'prescription',
  'followUp',
  'nextDueDate',
  'title',
  'priority',
  'category',
  'amount',
};

String _display(Object? value) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? '—' : text;
}

/// Labelled fields whose value differs between [mine] and [server]; blank and missing count as the same.
List<FieldDifference> differencesBetween(
  Map<String, dynamic> mine,
  Map<String, dynamic> server,
) => [
  for (final key in mine.keys)
    if (conflictFieldKeys.contains(key) &&
        _display(mine[key]) != _display(server[key]))
      FieldDifference(key, _display(mine[key]), _display(server[key])),
];

/// Runs [save]. When the server answers 412 because the record changed, its copy goes to
/// [keepServerCopy] (so the cache shows it) and the failure comes back with what differs from [mine].
/// Any other failure passes through unchanged. Both copies stay available: the form keeps the edit and
/// the cache has the server's.
Future<T> explainingConflict<T>(
  Future<T> Function() save, {
  required Map<String, dynamic> mine,
  required Future<void> Function(Map<String, dynamic> server) keepServerCopy,
}) async {
  try {
    return await save();
  } on AppException catch (e) {
    final error = e.error;
    final copy = error is OutOfDateError ? error.serverCopy : null;
    if (error is! OutOfDateError || copy == null) rethrow;
    await keepServerCopy(copy);
    throw AppException(error.withDifferences(differencesBetween(mine, copy)));
  }
}
