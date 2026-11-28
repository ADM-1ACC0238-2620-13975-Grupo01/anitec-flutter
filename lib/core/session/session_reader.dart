// Feature context: read access to the signed-in user for the data layer.

import 'user_session.dart';

/// Returns the signed-in user, or null when nobody is. Repositories receive this instead of the
/// session controller, so they stay free of Riverpod and are easy to test.
typedef SessionReader = UserSession? Function();
