import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraPreviewWidget extends StatelessWidget {
  final CameraController? controller;
  final VoidCallback onTakePicture;
  final bool isTaking;

  const CameraPreviewWidget({
    required this.controller,
    required this.onTakePicture,
    required this.isTaking,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return const SizedBox.expand(
        child: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    // 1. Obtener el ratio de la cámara en modo portrait.
    double cameraRatio = controller!.value.aspectRatio;
    if (cameraRatio > 1) cameraRatio = 1 / cameraRatio;

    return Stack(
      fit: StackFit.expand,
      children: [
        // 📷 Camera Preview con AspectRatio para dimensiones perfectas
        Container(
          color: const Color(0xFFF5F5F5),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 40.0,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: AspectRatio(
                  aspectRatio: cameraRatio,
                  child: CameraPreview(controller!),
                ),
              ),
            ),
          ),
        ),

        // 🎯 Botón capturar centrado
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: FloatingActionButton(
                heroTag: 'capture',
                backgroundColor: Colors.white,
                elevation: 4,
                onPressed: isTaking ? null : onTakePicture,
                child: isTaking
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF1B5E20),
                          ),
                        ),
                      )
                    : const Icon(
                        Icons.camera_alt,
                        color: Color(0xFF1B5E20),
                        size: 28,
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
