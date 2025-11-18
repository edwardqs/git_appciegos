import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../widgets/detection_info_box.dart';
import '../controller/camera_controller_helper.dart';
import '../../2_navigation_map/controller/route_provider.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import '../controller/object_detector_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _BoxesPainter extends CustomPainter {
  final List<DetectedObject> objects;
  final Size? imageSize;

  _BoxesPainter({required this.objects, required this.imageSize});

  @override
  void paint(Canvas canvas, Size size) {
    if (imageSize == null) return;
    final scaleX = size.width / imageSize!.width;
    final scaleY = size.height / imageSize!.height;
    final paint = Paint()
      ..color = Colors.greenAccent
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    for (final o in objects) {
      final r = o.boundingBox;
      final rect = Rect.fromLTWH(
        r.left * scaleX,
        r.top * scaleY,
        r.width * scaleX,
        r.height * scaleY,
      );
      canvas.drawRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BoxesPainter oldDelegate) {
    return oldDelegate.objects != objects || oldDelegate.imageSize != imageSize;
  }
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final CameraControllerHelper _cameraHelper;
  late final ObjectDetectorService _detector;
  List<DetectedObject> _objects = const [];
  Size? _imageSize;

  @override
  void initState() {
    super.initState();
    _cameraHelper = CameraControllerHelper()..initializeCamera(setState);
    _detector = ObjectDetectorService();
    debugPrint('ML: Initializing detector with model 2.tflite');
    _detector
        .initialize('2.tflite')
        .then((_) {
          debugPrint('ML: Detector initialized, waiting for camera...');
          return _cameraHelper.initializeFuture?.then((_) {
            debugPrint('ML: Camera initialized, starting stream...');
            _startStream();
          });
        })
        .catchError((e) {
          debugPrint('ML: Error during initialization: $e');
        });
  }

  @override
  void dispose() {
    _stopStream();
    _detector.dispose();
    _cameraHelper.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 1. Observamos si hay una ruta activa
    final currentRoute = ref.watch(navigationRouteProvider);
    final bool isNavigating = currentRoute.isNotEmpty;
    return Scaffold(
      body: FutureBuilder<void>(
        future: _cameraHelper.initializeFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError || _cameraHelper.controller == null) {
            return const Center(
              child: Text(
                'Error al cargar la cámara. ¿Aceptaste los permisos?',
                textAlign: TextAlign.center,
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.done) {
            return Stack(
              fit: StackFit.expand,
              children: [
                // Vista de cámara adaptada al tamaño del dispositivo
                ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.center,
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width:
                            _cameraHelper.controller!.value.previewSize!.height,
                        height:
                            _cameraHelper.controller!.value.previewSize!.width,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CameraPreview(_cameraHelper.controller!),
                            CustomPaint(
                              painter: _BoxesPainter(
                                objects: _objects,
                                imageSize: _imageSize,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Superposición de detecciones
                _buildDetectionOverlay(),
                // 2. Mostramos un indicador si estamos navegando
                if (isNavigating)
                  Positioned(
                    top: 60,
                    left: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.withAlpha(230),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Navegación activa. ¡Mirando obstáculos!',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          }

          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        },
      ),
    );
  }

  void _startStream() {
    debugPrint('ML: _startStream called');
    _cameraHelper.startImageStream((CameraImage image) {
      _imageSize = Size(image.width.toDouble(), image.height.toDouble());
      final rotation = InputImageRotation.rotation0deg;
      _detector.processCameraImage(image, rotation).then((objs) {
        if (!mounted) return;
        _objects = objs;
        setState(() {});
      });
    });
  }

  Future<void> _stopStream() async {
    await _cameraHelper.stopImageStream();
  }

  Widget _buildDetectionOverlay() {
    return Positioned(
      bottom: 24,
      left: 16,
      right: 16,
      child: Column(
        children: [
          for (final o in _objects.take(2)) ...[
            DetectionInfoBox(
              title: (o.labels.isNotEmpty ? o.labels.first.text : 'Objeto'),
              distance: '—',
              direction: '—',
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
