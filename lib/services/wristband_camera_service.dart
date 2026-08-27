import 'dart:io';

import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;

enum CameraScanErrorKind { permissionDenied, unavailable, initialization }

class CameraScanException implements Exception {
  const CameraScanException(this.kind, this.message);

  final CameraScanErrorKind kind;
  final String message;

  @override
  String toString() => message;
}

class WristbandCameraService {
  CameraController? _controller;
  int _session = 0;

  CameraController? get controller => _controller;

  bool get isInitialized =>
      _controller != null && _controller!.value.isInitialized;

  bool get isTorchOn =>
      _controller?.value.flashMode == FlashMode.torch;

  Future<void> initialize() async {
    await dispose();
    final session = ++_session;

    try {
      final cameras = await availableCameras();
      if (session != _session) {
        return;
      }
      if (cameras.isEmpty) {
        throw const CameraScanException(
          CameraScanErrorKind.unavailable,
          'No camera was found on this device.',
        );
      }

      final selected = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final next = CameraController(
        selected,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      try {
        await next.initialize();
      } on CameraException catch (error) {
        await next.dispose();
        throw _mapCameraException(error);
      }

      if (session != _session) {
        await next.dispose();
        return;
      }

      _controller = next;
    } on CameraScanException {
      rethrow;
    } on CameraException catch (error) {
      throw _mapCameraException(error);
    } catch (_) {
      throw const CameraScanException(
        CameraScanErrorKind.initialization,
        'The camera could not be started. Check that no other app is using it and try again.',
      );
    }
  }

  Future<bool> enableTorchSupport() async {
    final camera = _controller;
    if (camera == null || !camera.value.isInitialized) {
      return false;
    }
    try {
      await camera.setFlashMode(FlashMode.off);
      return true;
    } on CameraException {
      return false;
    }
  }

  Future<void> setTorchEnabled(bool enabled) async {
    final camera = _controller;
    if (camera == null || !camera.value.isInitialized) {
      return;
    }
    await camera.setFlashMode(enabled ? FlashMode.torch : FlashMode.off);
  }

  Future<XFile> takePicture() async {
    final camera = _controller;
    if (camera == null || !camera.value.isInitialized) {
      throw const CameraScanException(
        CameraScanErrorKind.initialization,
        'The camera is not ready to capture.',
      );
    }
    if (camera.value.isTakingPicture) {
      throw const CameraScanException(
        CameraScanErrorKind.initialization,
        'A capture is already in progress.',
      );
    }
    try {
      return await camera.takePicture();
    } on CameraException catch (error) {
      throw _mapCameraException(error);
    }
  }

  Future<void> pausePreview() async {
    final camera = _controller;
    if (camera == null || !camera.value.isInitialized) {
      return;
    }
    if (camera.value.isPreviewPaused) {
      return;
    }
    await camera.pausePreview();
  }

  Future<void> resumePreview() async {
    final camera = _controller;
    if (camera == null || !camera.value.isInitialized) {
      return;
    }
    if (!camera.value.isPreviewPaused) {
      return;
    }
    await camera.resumePreview();
  }

  Future<void> dispose() async {
    _session++;
    final camera = _controller;
    _controller = null;
    await camera?.dispose();
  }

  CameraScanException _mapCameraException(CameraException error) {
    switch (error.code) {
      case 'CameraAccessDenied':
      case 'CameraAccessDeniedWithoutPrompt':
      case 'CameraAccessRestricted':
        return const CameraScanException(
          CameraScanErrorKind.permissionDenied,
          'Camera permission is required to scan the H₂S color patch. Grant camera access, then try again.',
        );
      default:
        return CameraScanException(
          CameraScanErrorKind.initialization,
          error.description?.isNotEmpty == true
              ? error.description!
              : 'The camera could not be started. Check that no other app is using it and try again.',
        );
    }
  }
}
