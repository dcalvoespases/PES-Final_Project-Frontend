import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../nav_bar.dart';
import '../../../product_catalog/presentation/pages/product_catalog_screen.dart';
import '../../domain/entities/waste_detection_response.dart';
import '../bloc/detect_bloc.dart';
import '../widgets/camera_preview_widget.dart';
import '../widgets/detection_dialog_widget.dart';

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
  Uint8List? _lastImageBytes;
  DetectBloc? _detectBloc;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCameras();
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
        _isTaking) {
      return;
    }

    try {
      setState(() => _isTaking = true);
      final XFile file = await _controller!.takePicture();

      if (!mounted) return;

      final Uint8List bytes = await file.readAsBytes();
      setState(() => _lastImageBytes = bytes);

      try {
        final f = File(file.path);
        if (await f.exists()) await f.delete();
      } catch (_) {}

      _detectBloc?.add(DetectRequested(bytes));
    } catch (e) {
      debugPrint('Error capturando imagen: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.errorCapturingImage),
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

  String _localizedContainerName(String className) {
    final loc = AppLocalizations.of(context)!;
    switch (className) {
      case 'PlasticContainer':
        return loc.containerPlastic;
      case 'GlassContainer':
        return loc.containerGlass;
      case 'PaperContainer':
        return loc.containerPaper;
      case 'OrganicContainer':
        return loc.containerOrganic;
      case 'MetalContainer':
        return loc.containerMetal;
      default:
        return loc.uknownLabel;
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color pageBackground = Color(0xFFF5F5F5);
    const Color accentColor = Color(0xFF4E8138);

    return BlocProvider<DetectBloc>.value(
      value: _detectBloc!,
      child: Scaffold(
        backgroundColor: pageBackground,
        appBar: AppBar(
          backgroundColor: pageBackground,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Text(
            AppLocalizations.of(context)!.scannerTitle,
            style: GoogleFonts.montserrat(
              color: Colors.black,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(
                Icons.library_books,
                color: accentColor,
                size: 28,
              ),
              tooltip: AppLocalizations.of(context)!.productCatalog,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProductCatalogScreen()),
                );
              },
            ),
            const SizedBox(width: 8),
          ],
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
                    child: CircularProgressIndicator(color: accentColor),
                  )
                : _controller == null || !_controller!.value.isInitialized
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Text(
                            AppLocalizations.of(context)!.scannerPlaceholder,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.montserrat(
                                color: Colors.black54, fontSize: 20),
                          ),
                        ),
                      )
                    : CameraPreviewWidget(
                        controller: _controller,
                        onTakePicture: _takePicture,
                        isTaking: _isTaking,
                      ),
          ),
        ),
        bottomNavigationBar: const NavBar(currentScreen: 'scanner'),
      ),
    );
  }

  void _showDetectionDialog(WasteDetectionResponse result) {
    showDialog(
      context: context,
      builder: (context) => DetectionDialogWidget(
        result: result,
        imageBytes: _lastImageBytes,
        getLocalizedName: _localizedContainerName,
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.error_outline,
                  color: Colors.red[500],
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context)!.error,
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4E8138),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.close,
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
