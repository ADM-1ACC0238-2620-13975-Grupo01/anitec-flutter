// Feature context: state of the screen where the rancher answers veterinarian requests.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_error.dart';
import '../../veterinary/veterinary_providers.dart';
import '../consent_providers.dart';
import '../domain/consent.dart';

/// What the consent screen shows.
class ConsentState {
  const ConsentState({
    this.links = const [],
    this.loading = true,
    this.actingId,
    this.error,
  });

  final List<VeterinarianLink> links;

  /// True until the first answer of the server, good or bad.
  final bool loading;

  /// Link whose request or access is being answered; its buttons wait for the server.
  final int? actingId;

  /// Why the last load failed; shown only while there is nothing to show.
  final AppError? error;

  ConsentState copyWith({
    List<VeterinarianLink>? links,
    bool? loading,
    int? actingId,
    bool clearActing = false,
    AppError? error,
    bool clearError = false,
  }) => ConsentState(
    links: links ?? this.links,
    loading: loading ?? this.loading,
    actingId: clearActing ? null : actingId ?? this.actingId,
    error: clearError ? null : error ?? this.error,
  );
}

final consentControllerProvider =
    NotifierProvider.autoDispose<ConsentController, ConsentState>(
      ConsentController.new,
    );

/// The rancher's list of veterinarian requests, with accept, reject and revoke. The server decides, so
/// every action is online-only and the list is read again afterwards, whatever the outcome.
class ConsentController extends Notifier<ConsentState> {
  @override
  ConsentState build() {
    Future.microtask(load);
    return const ConsentState();
  }

  /// Reads the links from the server. A failure keeps the list that was already shown.
  Future<void> load() async {
    try {
      final links = await ref.read(consentRepositoryProvider).links();
      if (!ref.mounted) return;
      state = state.copyWith(links: links, loading: false, clearError: true);
      ref.invalidate(pendingRequestsCountProvider);
    } on AppException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: e.error);
    }
  }

  /// Grants access. Returns null on success, or why it failed.
  Future<AppError?> accept(VeterinarianLink link) =>
      _act(link, ref.read(consentRepositoryProvider).accept);

  /// Closes the request without access. Returns null on success, or why it failed.
  Future<AppError?> reject(VeterinarianLink link) =>
      _act(link, ref.read(consentRepositoryProvider).reject);

  /// Withdraws the access. Returns null on success, or why it failed.
  Future<AppError?> revoke(VeterinarianLink link) =>
      _act(link, ref.read(consentRepositoryProvider).revoke);

  Future<AppError?> _act(
    VeterinarianLink link,
    Future<void> Function(int linkId) call,
  ) async {
    if (state.actingId != null) return null;
    state = state.copyWith(actingId: link.id);
    AppError? failure;
    try {
      await call(link.id);
      // The data this veterinarian may see changes with the answer: bring the clients up to date.
      unawaited(_refreshVeterinary());
    } on AppException catch (e) {
      failure = e.error;
    }
    if (!ref.mounted) return failure;
    state = state.copyWith(clearActing: true);
    // Whatever the outcome, the list shows what the server holds now.
    await load();
    return failure;
  }

  Future<void> _refreshVeterinary() async {
    try {
      await ref.read(veterinaryRepositoryProvider).refresh();
    } on AppException {
      // The cache of the veterinarian is refreshed again on their next refresh.
    }
  }
}
