// Feature context: scanner dependency providers.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../livestock/domain/livestock.dart';
import '../livestock/livestock_providers.dart';
import 'presentation/camera_view.dart';

/// Builds the camera preview. Tests replace it with a fake.
final cameraViewBuilderProvider = Provider<CameraViewBuilder>(
  (ref) => mobileScannerCameraView,
);

/// The animals the signed-in user may see, from the local cache. A veterinarian's cache holds only the
/// patients of the clients that accepted them, so a code of any other animal is not found.
final scannerAnimalsProvider = StreamProvider.autoDispose<List<Animal>>(
  (ref) => ref.watch(livestockRepositoryProvider).watchAnimals(),
);
