import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraPreviewWidget extends StatelessWidget {
  final CameraController? controller;
  final VoidCallback onTakePicture;
  final bool isTaking;

  const CameraPreviewWidget({required this.controller, required this.onTakePicture, required this.isTaking, super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return const SizedBox.expand(
        child: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // 1. Obtener el ratio del espacio disponible (pantalla menos appbar/navbar)
        final double screenRatio = constraints.maxWidth / constraints.maxHeight;

        // 2. Obtener el ratio de la cámara.
        // El plugin suele devolver width/height del sensor (landscape, ej: 1.77).
        // En portrait, el widget CameraPreview invierte esto internamente para mostrarlo bien.
        // Para nuestros cálculos de escala, queremos el ratio en modo portrait (ej: 0.56).
        double cameraRatio = controller!.value.aspectRatio;
        if (cameraRatio > 1) cameraRatio = 1 / cameraRatio;

        // 3. Calcular el factor de escala para lograr un efecto "BoxFit.cover"
        // Comparamos el ratio de la pantalla con el de la cámara para ver qué dimensión
        // debemos usar como base para escalar y que no queden barras negras.
        double scale;
        if (screenRatio < cameraRatio) {
          // La pantalla es más "alta/estrecha" que la cámara (ej: iPhone moderno).
          // Escalamos para que la altura de la cámara cubra la altura de la pantalla.
          scale = cameraRatio / screenRatio;
        } else {
          // La pantalla es más "ancha" que la cámara (o igual).
          // Escalamos para que la anchura de la cámara cubra la anchura de la pantalla.
          scale = screenRatio / cameraRatio;
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            // 📷 Camera Preview con escalado y recorte (Cover)
            ClipRect(
              child: Transform.scale(
                scale: scale,
                child: Center(
                  child: CameraPreview(controller!),
                ),
              ),
            ),

            // 🎨 Overlay gradient para el botón
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.3),
                      Colors.black.withOpacity(0.5),
                    ],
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
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: FloatingActionButton(
                    heroTag: 'capture',
                    backgroundColor: Colors.white,
                    elevation: 0,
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
      },
    );
  }
}
