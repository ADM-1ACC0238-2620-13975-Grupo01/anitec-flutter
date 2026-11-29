// Feature context: state of the financial list and form.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/home/home_controller.dart';
import '../../core/network/app_error.dart';
import '../../core/outbox/offline_create.dart';
import '../../core/session/session_controller.dart';
import '../domain/financial_record.dart';
import '../financial_providers.dart';

/// Filters of the list; a new one starts with none.
final financialFilterProvider =
    NotifierProvider.autoDispose<FinancialFilterController, FinancialFilter>(
      FinancialFilterController.new,
    );

class FinancialFilterController extends Notifier<FinancialFilter> {
  @override
  FinancialFilter build() => const FinancialFilter();

  void setType(String? type) =>
      state = state.copyWith(type: type, clearType: type == null);

  void setCategory(String? category) => state = state.copyWith(
    category: category,
    clearCategory: category == null,
  );

  void setDates(String from, String to) =>
      state = state.copyWith(from: from, to: to);

  void clear() => state = const FinancialFilter();
}

/// What the list shows: the cached records, the active filter and the totals of what passes it.
class FinancialView {
  const FinancialView({
    required this.all,
    required this.visible,
    required this.summary,
  });

  /// Every cached record.
  final List<FinancialRecord> all;

  /// The records that pass the filter, newest first.
  final List<FinancialRecord> visible;

  /// Income, expenses and balance of [visible].
  final FinancialSummary summary;
}

/// The cache with the filter applied. Null until the first read of the cache.
final financialViewProvider = Provider.autoDispose<FinancialView?>((ref) {
  final records = ref.watch(financialRecordsProvider).value;
  if (records == null) return null;
  final visible = ref.watch(financialFilterProvider).apply(records);
  return FinancialView(
    all: records,
    visible: visible,
    summary: FinancialScope.summarize(visible),
  );
});

class FinancialListState {
  const FinancialListState({this.refreshing = false, this.error});

  final bool refreshing;

  /// Why the last refresh or delete failed; cleared when the screen has shown it.
  final AppError? error;
}

final financialListControllerProvider =
    NotifierProvider.autoDispose<FinancialListController, FinancialListState>(
      FinancialListController.new,
    );

/// Refreshes the cache on open and on pull, and deletes records (online only).
class FinancialListController extends Notifier<FinancialListState> {
  @override
  FinancialListState build() {
    Future.microtask(refresh);
    return const FinancialListState();
  }

  Future<void> refresh() async {
    state = const FinancialListState(refreshing: true);
    try {
      await ref.read(financialRepositoryProvider).refresh();
      if (ref.mounted) state = const FinancialListState();
    } on AppException catch (e) {
      if (ref.mounted) state = FinancialListState(error: e.error);
    }
  }

  /// Deletes [record] against the version the user saw. A failure is kept in [FinancialListState.error].
  Future<void> delete(FinancialRecord record) async {
    try {
      await ref
          .read(financialRepositoryProvider)
          .delete(record.id, version: record.version);
    } on AppException catch (e) {
      if (ref.mounted) state = FinancialListState(error: e.error);
    }
  }

  void errorShown() => state = const FinancialListState();
}

/// State of the create and edit form.
class FinancialFormState {
  const FinancialFormState({
    this.type = FinancialTypes.income,
    this.category = FinancialCategories.milkSale,
    this.amount = '',
    required this.date,
    this.description = '',
    this.showErrors = false,
    this.saving = false,
    this.done = false,
    this.queued = false,
    this.error,
    this.conflict,
  });

  final String type;
  final String category;

  /// What the user typed, so a decimal comma or a half-typed number is kept as it is.
  final String amount;
  final String date;
  final String description;
  final bool showErrors;
  final bool saving;

  /// The record was saved (or queued); the form closes.
  final bool done;

  /// The record was kept on the device because there is no connection.
  final bool queued;
  final AppError? error;

  /// Set when the server refused the edit because the record changed after the form opened.
  final OutOfDateError? conflict;

  double? get parsedAmount => parseAmount(amount);
  bool get amountValid =>
      parsedAmount != null && FinancialScope.isValidAmount(parsedAmount!);
  bool get dateValid => date.trim().isNotEmpty;
  bool get isValid => amountValid && dateValid;

  FinancialFormState copyWith({
    String? type,
    String? category,
    String? amount,
    String? date,
    String? description,
    bool? showErrors,
    bool? saving,
    bool? done,
    bool? queued,
    AppError? error,
    bool clearError = false,
    OutOfDateError? conflict,
    bool clearConflict = false,
  }) => FinancialFormState(
    type: type ?? this.type,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    description: description ?? this.description,
    showErrors: showErrors ?? this.showErrors,
    saving: saving ?? this.saving,
    done: done ?? this.done,
    queued: queued ?? this.queued,
    error: clearError ? null : error ?? this.error,
    conflict: clearConflict ? null : conflict ?? this.conflict,
  );
}

/// A form for a new record (`null`) or for the record with that id.
final financialFormControllerProvider = NotifierProvider.autoDispose
    .family<FinancialFormController, FinancialFormState, int?>(
      FinancialFormController.new,
    );

class FinancialFormController extends Notifier<FinancialFormState> {
  FinancialFormController(this.recordId);

  /// Record being edited, or null for a new one.
  final int? recordId;

  // Version the edit started from; resolving a conflict with "keep mine" moves it forward.
  int _baseVersion = 1;

  @override
  FinancialFormState build() {
    final today = ref.read(clockProvider)();
    if (recordId != null) Future.microtask(_load);
    return FinancialFormState(date: isoDay(today));
  }

  Future<void> _load() async {
    final records = await ref
        .read(financialRepositoryProvider)
        .watchRecords()
        .first;
    if (!ref.mounted) return;
    final record = records.where((r) => r.id == recordId).firstOrNull;
    if (record == null) {
      // The record is gone from the cache (for example after a refresh): nothing to edit.
      state = state.copyWith(done: true);
      return;
    }
    _baseVersion = record.version;
    state = state.copyWith(
      type: record.type,
      category: record.category,
      amount: amountToInput(record.amount),
      date: record.date.length >= 10
          ? record.date.substring(0, 10)
          : record.date,
      description: record.description,
    );
  }

  void setType(String value) => state = state.copyWith(type: value);

  void setCategory(String value) => state = state.copyWith(category: value);

  void setAmount(String value) => state = state.copyWith(amount: value);

  void setDate(String value) => state = state.copyWith(date: value);

  void setDescription(String value) =>
      state = state.copyWith(description: value);

  /// The user keeps their edit over the version that appeared meanwhile: it is sent again against it.
  Future<void> keepMine() {
    final conflict = state.conflict;
    if (conflict != null) {
      _baseVersion = conflict.currentVersion ?? _baseVersion;
    }
    state = state.copyWith(clearConflict: true);
    return save();
  }

  /// The user takes the server's version, which the cache already holds, so the form just closes.
  void useServer() => state = state.copyWith(clearConflict: true, done: true);

  /// The user goes back to the form with their edit.
  void dismissConflict() => state = state.copyWith(clearConflict: true);

  void errorShown() => state = state.copyWith(clearError: true);

  Future<void> save() async {
    final current = state;
    if (current.saving) return;
    final session = ref.read(sessionControllerProvider);
    if (session is! SignedIn) return;
    if (!current.isValid) {
      state = current.copyWith(showErrors: true);
      return;
    }
    state = current.copyWith(saving: true, clearError: true);
    final draft = FinancialDraft(
      ownerId: session.session.userId,
      type: current.type,
      category: current.category,
      amount: current.parsedAmount!,
      date: current.date.trim(),
      description: current.description,
    );
    final repository = ref.read(financialRepositoryProvider);
    try {
      var queued = false;
      if (recordId == null) {
        queued = await repository.create(draft) is Queued;
      } else {
        await repository.update(recordId!, draft, version: _baseVersion);
      }
      if (ref.mounted) {
        state = state.copyWith(saving: false, done: true, queued: queued);
      }
    } on AppException catch (e) {
      if (!ref.mounted) return;
      final error = e.error;
      state = error is OutOfDateError
          ? state.copyWith(saving: false, conflict: error)
          : state.copyWith(saving: false, error: error);
    }
  }
}

/// `yyyy-MM-dd` of a day.
String isoDay(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';
