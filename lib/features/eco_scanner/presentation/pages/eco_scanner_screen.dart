import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/detect_bloc.dart';
import '../../domain/entities/waste_detection_response.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../nav_bar.dart';

/// Pantalla principal del escáner con preview de cámara
class EcoScannerScreen extends StatefulWidget {
  const EcoScannerScreen({super.key});

  @override
  State<EcoScannerScreen> createState() => _EcoScannerScreenState();
}

class _EcoScannerScreenState extends State<EcoScannerScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isInitializing = true;
  bool _isTaking = false;
  bool _isShowingProgress = false;
  Uint8List? _lastImageBytes; // Guardar bytes de la última foto
  DetectBloc? _detectBloc;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCameras();
    // instantiate a DetectBloc for this screen
    _detectBloc = sl<DetectBloc>();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _detectBloc?.close();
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
    if (_controller == null ||
        !_controller!.value.isInitialized ||
        _isTaking) return;

    try {
      setState(() => _isTaking = true);
      final XFile file = await _controller!.takePicture();

      if (!mounted) return;

      // Leer bytes de la imagen temporaly guardarlos
      final Uint8List bytes = await file.readAsBytes();
      setState(() => _lastImageBytes = bytes);

      // Eliminar archivo temporal
      try {
        final f = File(file.path);
        if (await f.exists()) await f.delete();
      } catch (_) {}

      // Dispatch to the bloc instance created in initState
      _detectBloc?.add(DetectRequested(bytes));
    } catch (e) {
      debugPrint('Error capturando imagen: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)?.errorCapturingImage ??
              'Error capturando imagen'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isTaking = false);
    }
  }

  void _showProgress() {
    if (!_isShowingProgress && mounted) {
      _isShowingProgress = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );
    }
  }

  void _hideProgress() {
    if (_isShowingProgress && mounted) {
      _isShowingProgress = false;
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFF38A83F);

    return BlocProvider<DetectBloc>.value(
      value: _detectBloc!,
      child: Scaffold(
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
      body: BlocListener<DetectBloc, DetectState>(
        listener: (context, state) {
          if (state is DetectLoading) {
            _showProgress();
          } else if (state is DetectSuccess) {
            _hideProgress();
            _showDetectionDialog(state.result);
          } else if (state is DetectFailure) {
            _hideProgress();
            _showErrorDialog(state.message);
          }
        },
        child: SafeArea(
          child: _isInitializing
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : _controller == null || !_controller!.value.isInitialized
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Text(
                          AppLocalizations.of(context)!.scannerPlaceholder,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 20),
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
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              FloatingActionButton(
                                heroTag: 'switch',
                                backgroundColor: Colors.white70,
                                onPressed: _switchCamera,
                                child: const Icon(Icons.cameraswitch,
                                    color: Colors.black),
                              ),
                              FloatingActionButton(
                                heroTag: 'capture',
                                backgroundColor: Colors.white,
                                onPressed: _takePicture,
                                child: _isTaking
                                    ? const CircularProgressIndicator()
                                    : const Icon(Icons.camera,
                                        color: Colors.black),
                              ),
                              const SizedBox(width: 48),
                            ],
                          ),
                        ),
                      ],
                    ),
        ),
      ),
      bottomNavigationBar: const NavBar(currentScreen: 'scanner'),
      ),
    );
  }

  // 🎯 Mejorado: Mostrar popup con imagen, contenedor y color
  void _showDetectionDialog(WasteDetectionResponse result) {
    final hasWaste = result.hasWaste;
    final confidence = result.confidence != null
        ? (result.confidence! * 100).toStringAsFixed(1)
        : '0';
    final count = result.count;
    final items = result.items;

    // Mapeo de contenedores y colores (ajusta según tu backend)
    const containerColors = {
      'PlasticContainer': Color(0xFFFFD700), // Amarillo
      'GlassContainer': Color(0xFF90EE90), // Verde claro
      'PaperContainer': Color(0xFFA0522D), // Marrón
      'OrganicContainer': Color(0xFF008000), // Verde oscuro
      'MetalContainer': Color(0xFFC0C0C0), // Plateado
    };

    const containerNames = {
      'PlasticContainer': 'Plástico',
      'GlassContainer': 'Vidrio',
      'PaperContainer': 'Papel',
      'OrganicContainer': 'Orgánico',
      'MetalContainer': 'Metal',
    };

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(
              hasWaste ? Icons.check_circle : Icons.info,
              color: hasWaste ? Colors.orange : Colors.green,
              size: 28,
            ),
            const SizedBox(width: 12),
            Text(
              hasWaste
                  ? AppLocalizations.of(context)?.detectionTitle ?? 'Detectado'
                  : AppLocalizations.of(context)?.noWasteDetected ??
                      'Sin residuos',
              style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 📷 Mostrar imagen pequeña si existe
              if (_lastImageBytes != null) ...[
                Container(
                  width: double.infinity,
                  height: 150,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      _lastImageBytes!,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              // 📊 Información de confianza
              Card(
                color: Colors.grey[100],
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${AppLocalizations.of(context)?.confidence ?? 'Confianza'}: $confidence%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${AppLocalizations.of(context)?.itemsDetected ?? 'Elementos'}: $count',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // 🎨 Mostrar contenedores detectados
              if (items.isNotEmpty) ...[
                Text(
                  AppLocalizations.of(context)?.containers ?? 'Contenedores',
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                for (var item in items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: _buildContainerCard(
                      className: item.className ?? 'Unknown',
                      confidence:
                          item.confidence != null
                              ? (item.confidence! * 100).toStringAsFixed(1)
                              : '0',
                      containerColors: containerColors,
                      containerNames: containerNames,
                    ),
                  ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppLocalizations.of(context)?.close ?? 'Cerrar'),
          ),
        ],
      ),
    );
  }

  // 🎨 Widget para mostrar cada contenedor con color
  Widget _buildContainerCard({
    required String className,
    required String confidence,
    required Map<String, Color> containerColors,
    required Map<String, String> containerNames,
  }) {
    final color = containerColors[className] ?? Colors.grey;
    final displayName = containerNames[className] ?? className;

    return Card(
      elevation: 4,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              color: color,
              child: Center(
                child: Text(
                  displayName.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${AppLocalizations.of(context)?.confidence ?? 'Confianza'}: $confidence%',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ❌ Mostrar error
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.error, color: Colors.red, size: 28),
            const SizedBox(width: 12),
            Text(AppLocalizations.of(context)?.error ?? 'Error'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppLocalizations.of(context)?.close ?? 'Cerrar'),
          ),
        ],
      ),
    );
  }
}
