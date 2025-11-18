import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:flutter/material.dart';
import 'dart:io' as io;
import 'package:path_provider/path_provider.dart';

class ObjectDetectorService {
  ObjectDetector? _objectDetector;
  bool _isDetecting = false;

  Future<void> initialize([String? modelPath]) async {
    if (modelPath != null && modelPath.isNotEmpty) {
      try {
        final model = await getModel(modelPath);
        final options = LocalObjectDetectorOptions(
          modelPath: model,
          classifyObjects: true,
          multipleObjects: true,
          mode: DetectionMode.stream,
        );
        _objectDetector = ObjectDetector(options: options);
        debugPrint('ML: local model loaded successfully at $model');
        return;
      } catch (e) {
        debugPrint('ML: Error loading local model: $e');
      }
    }

    _objectDetector = ObjectDetector(
      options: ObjectDetectorOptions(
        classifyObjects: true,
        multipleObjects: true,
        mode: DetectionMode.stream,
      ),
    );
    debugPrint('ML: using integrated detector');
  }

  // Función para procesar la imagen de la cámara
  Future<List<DetectedObject>> processCameraImage(
    CameraImage image,
    InputImageRotation rotation,
  ) async {
    if (_objectDetector == null) {
      debugPrint('ML: Detector is null, skipping processing');
      return [];
    }
    if (_isDetecting) return [];

    _isDetecting = true;
    try {
      final inputImage = _createInputImageFromCamera(image, rotation);
      if (inputImage == null) return [];

      final List<DetectedObject> objects = await _objectDetector!.processImage(
        inputImage,
      );
      if (objects.isNotEmpty) {
        final ids = objects.map((e) => e.trackingId).join(', ');
        debugPrint('ML: detected ${objects.length} objects. IDs: $ids');
      }
      return objects;
    } catch (e) {
      debugPrint("Error al procesar imagen: $e");
      return [];
    } finally {
      _isDetecting = false;
    }
  }

  // Cierra el detector
  void dispose() {
    _objectDetector?.close();
  }

  // --- Funciones Auxiliares ---

  // Obtiene la ruta del modelo desde los assets
  Future<String> getModel(String assetPath) async {
    if (io.Platform.isAndroid) {
      return 'flutter_assets/assets/ml/$assetPath';
    }
    final path =
        '${(await getApplicationDocumentsDirectory()).path}/$assetPath';
    await io.Directory(
      path.substring(0, path.lastIndexOf('/')),
    ).create(recursive: true);
    final file = io.File(path);
    if (!await file.exists()) {
      final byteData = await rootBundle.load('assets/ml/$assetPath');
      await file.writeAsBytes(
        byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        ),
      );
    }
    return file.path;
  }

  // Convierte el formato de CameraImage a InputImage para ML Kit.
  InputImage? _createInputImageFromCamera(
    CameraImage image,
    InputImageRotation rotation,
  ) {
    final inputImageFormat =
        InputImageFormatValue.fromRawValue(image.format.raw) ??
        InputImageFormat.nv21;

    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    final metadata = InputImageMetadata(
      size: Size(image.width.toDouble(), image.height.toDouble()),
      rotation: rotation,
      format: inputImageFormat,
      bytesPerRow: image.planes[0].bytesPerRow,
    );

    return InputImage.fromBytes(bytes: bytes, metadata: metadata);
  }
}
