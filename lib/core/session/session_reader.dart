// Riverpod-free session lookup injected into repositories to avoid retaining stale authentication state.

import 'user_session.dart';

/// Returns the signed-in user, or null when nobody is. Repositories receive this instead of the
/// session controller, so they stay free of Riverpod and are easy to test.
typedef SessionReader = UserSession? Function();
