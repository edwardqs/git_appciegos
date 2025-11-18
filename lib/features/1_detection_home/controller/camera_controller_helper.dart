import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

/// Clase auxiliar para encapsular la lógica de la cámara.
/// Permite mantener limpio el widget principal.
class CameraControllerHelper {
  CameraController? controller;
  Future<void>? initializeFuture;
  bool _isStreaming = false;

  Future<void> initializeCamera(void Function(VoidCallback fn) setState) async {
    try {
      final cameras = await availableCameras();
      final backCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      controller = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      initializeFuture = controller!.initialize();
      setState(() {}); // Forzamos rebuild
    } catch (e) {
      debugPrint("Error al inicializar la cámara: $e");
    }
  }

  void startImageStream(void Function(CameraImage image) onImage) {
    if (controller == null || _isStreaming) return;
    debugPrint('ML: Starting image stream...');
    controller!.startImageStream((image) {
      debugPrint('ML: Frame received: ${image.width}x${image.height}');
      onImage(image);
    });
    _isStreaming = true;
    debugPrint('ML: Image stream started successfully');
  }

  Future<void> stopImageStream() async {
    if (controller == null || !_isStreaming) return;
    await controller!.stopImageStream();
    _isStreaming = false;
  }

  void dispose() {
    _isStreaming = false;
    controller?.dispose();
  }
}
