import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

/// Clase auxiliar para encapsular la lógica de la cámara.
/// Permite mantener limpio el widget principal.
class CameraControllerHelper {
  CameraController? controller;
  Future<void>? initializeFuture;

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

  void dispose() {
    controller?.dispose();
  }
}
