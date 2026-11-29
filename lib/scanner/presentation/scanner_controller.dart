// Feature context: state of the scanner screen: the lookup result and the camera status.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../livestock/domain/livestock.dart';
import '../../livestock/livestock_providers.dart';
import '../domain/tag_resolver.dart';
import '../scanner_providers.dart';
import 'camera_view.dart';

/// Outcome of looking up a code: the matching animal, or the code that matched nothing.
sealed class ScanResult {
  const ScanResult();
}

final class ScanFound extends ScanResult {
  const ScanFound(this.animal);

  final Animal animal;
}

final class ScanNotFound extends ScanResult {
  const ScanNotFound(this.code);

  final String code;
}

/// What the camera area shows.
enum CameraStatus {
  /// The camera is shown (or is starting, which includes the system asking for the permission).
  active,
  permissionDenied,
  unavailable,
}

class ScannerState {
  const ScannerState({
    this.result,
    this.camera = CameraStatus.active,
    this.cameraAttempt = 0,
  });

  final ScanResult? result;
  final CameraStatus camera;

  /// Changes each time the camera is asked for again, so the preview starts over.
  final int cameraAttempt;

  ScannerState copyWith({
    ScanResult? Function()? result,
    CameraStatus? camera,
    int? cameraAttempt,
  }) => ScannerState(
    result: result != null ? result() : this.result,
    camera: camera ?? this.camera,
    cameraAttempt: cameraAttempt ?? this.cameraAttempt,
  );
}

/// Looks up scanned or typed codes among the user's own cached animals, so it also works without a
/// connection. While a result is on screen, further detections are ignored: the camera sees the same
/// code many times a second.
final scannerControllerProvider =
    NotifierProvider.autoDispose<ScannerController, ScannerState>(
      ScannerController.new,
    );

class ScannerController extends Notifier<ScannerState> {
  @override
  ScannerState build() {
    // Keeps the cached animals subscribed while the scanner is open.
    ref.listen(scannerAnimalsProvider, (_, _) {});
    // Best effort: with no connection the cached animals are used.
    Future.microtask(_refreshAnimals);
    return const ScannerState();
  }

  Future<void> _refreshAnimals() async {
    try {
      await ref.read(livestockRepositoryProvider).refresh();
    } on Object {
      // The cache is what the lookup uses; a failed refresh changes nothing here.
    }
  }

  /// Called by the camera for every code it reads, and by the manual field; ignored while a result is
  /// shown or when the text is blank.
  void onCodeDetected(String raw) {
    if (state.result != null || raw.trim().isEmpty) return;
    final animals = ref.read(scannerAnimalsProvider).value ?? const <Animal>[];
    final animal = TagResolver.resolve(raw, animals);
    final result = animal != null
        ? ScanFound(animal)
        : ScanNotFound(raw.trim());
    state = state.copyWith(result: () => result);
  }

  /// Looks up the typed [code], replacing any result on screen.
  void lookUp(String code) {
    if (code.trim().isEmpty) return;
    state = state.copyWith(result: () => null);
    onCodeDetected(code);
  }

  /// Clears the result so the camera can scan again.
  void scanAgain() => state = state.copyWith(result: () => null);

  void onCameraFailure(CameraFailure failure) => state = state.copyWith(
    camera: switch (failure) {
      CameraFailure.permissionDenied => CameraStatus.permissionDenied,
      CameraFailure.unavailable => CameraStatus.unavailable,
    },
  );

  /// Asks for the camera again, which asks for the permission again if the system allows it.
  void retryCamera() => state = state.copyWith(
    camera: CameraStatus.active,
    cameraAttempt: state.cameraAttempt + 1,
  );
}
