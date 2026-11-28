// Feature context: session access for the data layer.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'session_controller.dart';
import 'session_reader.dart';

/// Reads the signed-in user at the moment of each call, so a repository never keeps a stale one.
final sessionReaderProvider = Provider<SessionReader>(
  (ref) => () {
    final state = ref.read(sessionControllerProvider);
    return state is SignedIn ? state.session : null;
  },
);
