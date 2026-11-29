// Feature context: consent dependency providers and the pending requests counter.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/network_providers.dart';
import '../core/session/session_controller.dart';
import '../core/session/session_providers.dart';
import '../core/session/user_session.dart';
import 'data/consent_repository_impl.dart';
import 'domain/consent.dart';
import 'domain/consent_repository.dart';

/// Consent repository of the rancher.
final consentRepositoryProvider = Provider<ConsentRepository>(
  (ref) => ConsentRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(sessionReaderProvider),
  ),
);

/// Requests waiting for the rancher's answer, for the badge of the "More" tab. It keeps the last known
/// number while a reload runs or fails: the badge is a hint, not a source of truth. The consent screen
/// invalidates it after every change.
final pendingRequestsCountProvider = FutureProvider<int>(retry: _noRetry, (
  ref,
) async {
  // A veterinarian has no requests to answer, and another user must not inherit the last count.
  final state = ref.watch(sessionControllerProvider);
  if (state is! SignedIn || state.session.role != UserRole.rancher) return 0;
  final links = await ref.watch(consentRepositoryProvider).links();
  return links.pending.length;
});

/// The badge is a hint: a failed load is not tried again on its own, the next change of the screen does.
Duration? _noRetry(int retryCount, Object error) => null;
