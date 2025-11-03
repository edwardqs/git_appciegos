import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../../../core/theme/app_colors.dart';
import '../widgets/detection_info_box.dart';
import '../controller/camera_controller_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final CameraControllerHelper _cameraHelper;

  @override
  void initState() {
    super.initState();
    _cameraHelper = CameraControllerHelper()..initializeCamera(setState);
  }

  @override
  void dispose() {
    _cameraHelper.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                        width: _cameraHelper.controller!.value.previewSize!.height,
                        height: _cameraHelper.controller!.value.previewSize!.width,
                        child: CameraPreview(_cameraHelper.controller!),
                      ),
                    ),
                  ),
                ),
                // Superposición de detecciones
                _buildDetectionOverlay(),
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

  Widget _buildDetectionOverlay() {
    return Positioned(
      bottom: 24,
      left: 16,
      right: 16,
      child: Column(
        children: const [
          DetectionInfoBox(
            title: 'Persona detectada',
            distance: '2.3m',
            direction: 'frente',
          ),
          SizedBox(height: 12),
          DetectionInfoBox(
            title: 'Cilindro de basura detectado',
            distance: '1.9m',
            direction: 'frente',
          ),
        ],
      ),
    );
  }
}
