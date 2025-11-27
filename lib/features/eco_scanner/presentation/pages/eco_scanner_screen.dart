import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../l10n/app_localizations.dart';

/// Pantalla principal del escáner con preview de cámara
class EcoScannerScreen extends StatefulWidget {
  const EcoScannerScreen({super.key});

  @override
  State<EcoScannerScreen> createState() => _EcoScannerScreenState();
}

class _EcoScannerScreenState extends State<EcoScannerScreen> with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isInitializing = true;
  bool _isTaking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCameras();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      controller.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initController(controller.description);
    }
  }

  Future<void> _initCameras() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isNotEmpty) {
        await _initController(_cameras.first);
      }
    } on CameraException catch (e) {
      // ignore; show UI message
      debugPrint('Camera error: $e');
    } finally {
      if (mounted) setState(() => _isInitializing = false);
    }
  }

  Future<void> _initController(CameraDescription description) async {
    final old = _controller;
    if (old != null) {
      await old.dispose();
    }

    final controller = CameraController(
      description,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    try {
      await controller.initialize();
      if (mounted) setState(() => _controller = controller);
    } on CameraException catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) return;
    final current = _controller?.description;
    final index = _cameras.indexWhere((c) => c.name == current?.name);
    final next = _cameras[(index + 1) % _cameras.length];
    await _initController(next);
  }

  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized || _isTaking) return;
    try {
      setState(() => _isTaking = true);
      final XFile file = await _controller!.takePicture();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Foto guardada: ${file.path}')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error capturando imagen')));
    } finally {
      if (mounted) setState(() => _isTaking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFF38A83F);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Center(
          child: Text(
            AppLocalizations.of(context)!.scannerTitle,
            style: GoogleFonts.montserrat(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: _isInitializing
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : _controller == null || !_controller!.value.isInitialized
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        AppLocalizations.of(context)!.scannerPlaceholder,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 20),
                      ),
                    ),
                  )
                : Stack(
                    children: [
                      CameraPreview(_controller!),
                      Positioned(
                        bottom: 24,
                        left: 24,
                        right: 24,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            FloatingActionButton(
                              heroTag: 'switch',
                              backgroundColor: Colors.white70,
                              onPressed: _switchCamera,
                              child: const Icon(Icons.cameraswitch, color: Colors.black),
                            ),
                            FloatingActionButton(
                              heroTag: 'capture',
                              backgroundColor: Colors.white,
                              onPressed: _takePicture,
                              child: _isTaking ? const CircularProgressIndicator() : const Icon(Icons.camera, color: Colors.black),
                            ),
                            const SizedBox(width: 48),
                          ],
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
