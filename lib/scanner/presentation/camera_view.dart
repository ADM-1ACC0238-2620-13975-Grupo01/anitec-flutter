// Feature context: the camera preview that reads QR codes and barcodes, behind a builder so tests can fake it.

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Why the camera cannot be used.
enum CameraFailure {
  /// The user refused the camera permission.
  permissionDenied,

  /// There is no camera, or it failed to start.
  unavailable,
}

/// Builds the camera preview. It reports every code it reads through [onCode], and a camera that cannot
/// be used through [onFailure]; [placeholder] is shown until the first frame, which is also while the
/// system asks for the permission.
typedef CameraViewBuilder = Widget Function(
  BuildContext context, {
  required ValueChanged<String> onCode,
  required ValueChanged<CameraFailure> onFailure,
  required Widget placeholder,
});

/// The real camera, from `mobile_scanner`. It starts on its own, which asks for the permission, and
/// releases the camera when it leaves the screen.
Widget mobileScannerCameraView(
  BuildContext context, {
  required ValueChanged<String> onCode,
  required ValueChanged<CameraFailure> onFailure,
  required Widget placeholder,
}) => _MobileScannerCameraView(
  onCode: onCode,
  onFailure: onFailure,
  placeholder: placeholder,
);

class _MobileScannerCameraView extends StatefulWidget {
  const _MobileScannerCameraView({
    required this.onCode,
    required this.onFailure,
    required this.placeholder,
  });

  final ValueChanged<String> onCode;
  final ValueChanged<CameraFailure> onFailure;
  final Widget placeholder;

  @override
  State<_MobileScannerCameraView> createState() =>
      _MobileScannerCameraViewState();
}

class _MobileScannerCameraViewState extends State<_MobileScannerCameraView> {
  // The codes of the animal tags: QR and the common barcodes.
  final _controller = MobileScannerController(
    formats: const [
      BarcodeFormat.qrCode,
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.dataMatrix,
    ],
  );
  bool _failureReported = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.isNotEmpty) {
        widget.onCode(value);
        return;
      }
    }
  }

  Widget _onError(BuildContext context, MobileScannerException error) {
    if (!_failureReported) {
      _failureReported = true;
      final failure = error.errorCode == MobileScannerErrorCode.permissionDenied
          ? CameraFailure.permissionDenied
          : CameraFailure.unavailable;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onFailure(failure);
      });
    }
    return widget.placeholder;
  }

  @override
  Widget build(BuildContext context) => MobileScanner(
    controller: _controller,
    onDetect: _onDetect,
    errorBuilder: _onError,
    placeholderBuilder: (context) => widget.placeholder,
  );
}
