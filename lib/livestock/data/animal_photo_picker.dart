// Feature context: taking or choosing the photo of an animal (US-009).

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

/// Where the photo comes from.
enum PhotoSource { camera, gallery }

/// Why no photo came back.
enum PhotoPickFailure {
  /// The user closed the camera or the gallery without choosing.
  cancelled,

  /// The camera (or gallery) permission was denied. The gallery needs no permission on Android.
  cameraDenied,

  /// The device has no camera.
  cameraUnavailable,
}

/// A photo ready to upload, or the reason there is none.
class PhotoPick {
  const PhotoPick.photo(Uint8List this.bytes) : failure = null;
  const PhotoPick.failed(PhotoPickFailure this.failure) : bytes = null;

  /// JPEG bytes, already resized.
  final Uint8List? bytes;
  final PhotoPickFailure? failure;
}

/// Gets the photo of an animal from the camera or the gallery. Tests replace it.
abstract interface class AnimalPhotoPicker {
  Future<PhotoPick> pick(PhotoSource source);
}

/// [AnimalPhotoPicker] over the `image_picker` plugin.
///
/// Like the Android app, the photo is made at most [maxSide] pixels on its longest side and encoded as
/// JPEG with [jpegQuality]: phone photos are several MB, and this keeps the upload far below the API limit
/// and the mobile data cost low. The plugin also applies the EXIF rotation of the camera.
class ImagePickerPhotoPicker implements AnimalPhotoPicker {
  ImagePickerPhotoPicker([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  static const maxSide = 1600.0;
  static const jpegQuality = 85;

  final ImagePicker _picker;

  @override
  Future<PhotoPick> pick(PhotoSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source == PhotoSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: maxSide,
        maxHeight: maxSide,
        imageQuality: jpegQuality,
      );
      if (file == null) {
        return const PhotoPick.failed(PhotoPickFailure.cancelled);
      }
      return PhotoPick.photo(await file.readAsBytes());
    } on PlatformException catch (e) {
      return PhotoPick.failed(
        e.code.contains('no_available_camera')
            ? PhotoPickFailure.cameraUnavailable
            : e.code.contains('denied')
            ? PhotoPickFailure.cameraDenied
            : PhotoPickFailure.cancelled,
      );
    }
  }
}
