// Feature context: refresh state of the analytics screen.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_error.dart';
import '../../core/sync/sync_providers.dart';

class AnalyticsRefreshState {
  const AnalyticsRefreshState({this.refreshing = false, this.error});

  final bool refreshing;

  /// Why the last refresh failed; cleared when the screen has shown it.
  final AppError? error;
}

final analyticsRefreshProvider =
    NotifierProvider.autoDispose<AnalyticsRefresh, AnalyticsRefreshState>(
      AnalyticsRefresh.new,
    );

/// Refreshes the cache on open and on pull. The charts read the cache, so they update as it fills.
/// The refresher goes in dependency order (clients, farms, records, finance), and skips what the
/// role does not have.
class AnalyticsRefresh extends Notifier<AnalyticsRefreshState> {
  @override
  AnalyticsRefreshState build() {
    Future.microtask(refresh);
    return const AnalyticsRefreshState();
  }

  Future<void> refresh() async {
    state = const AnalyticsRefreshState(refreshing: true);
    try {
      await ref.read(dataRefresherProvider).refreshAll();
      if (ref.mounted) state = const AnalyticsRefreshState();
    } on AppException catch (e) {
      if (ref.mounted) state = AnalyticsRefreshState(error: e.error);
    }
  }

  void errorShown() => state = const AnalyticsRefreshState();
}
