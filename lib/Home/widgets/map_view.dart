import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:peskaos_front/locations.dart' as locations;

class MapView extends StatefulWidget {
  final GoogleMapController? controller;
  final Set<Marker> markers;
  final Function(GoogleMapController) onMapCreated;
  final VoidCallback? onMapTap;
  final dynamic currentPosition;
  final locations.RecyclingPoint? selectedPoint;

  const MapView({
    required this.markers, 
    required this.onMapCreated, 
    required this.currentPosition, 
    required this.controller, 
    super.key,
    this.onMapTap,
    this.selectedPoint,
  });

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  static const CameraPosition _defaultPosition = CameraPosition(
    target: LatLng(41.3891111, 2.11369445), 
    zoom: 10,
  );

  bool _hasError = false;

  @override
  void didUpdateWidget(MapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Si hay un punto seleccionado nuevo, animar la cámara
    if (widget.selectedPoint != null && 
        oldWidget.selectedPoint != widget.selectedPoint &&
        widget.controller != null) {
      try {
        widget.controller!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(
                widget.selectedPoint!.latitude,
                widget.selectedPoint!.longitude,
              ),
              zoom: 16,
            ),
          ),
        );
      } catch (e) {
        debugPrint('Error animating camera: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.map, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Error al cargar el mapa',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            const Text(
              'Por favor, reinicia la aplicación',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                setState(() => _hasError = false);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final mapBottomPadding = bottomPadding > 0 ? bottomPadding + 6.0 : 80.0;
    
    // Posición inicial: priorizar punto seleccionado > ubicación actual > default
    final CameraPosition initialPosition;
    if (widget.selectedPoint != null) {
      initialPosition = CameraPosition(
        target: LatLng(widget.selectedPoint!.latitude, widget.selectedPoint!.longitude),
        zoom: 16,
      );
    } else if (widget.currentPosition != null) {
      initialPosition = CameraPosition(
        target: LatLng(widget.currentPosition.latitude, widget.currentPosition.longitude),
        zoom: 14,
      );
    } else {
      initialPosition = _defaultPosition;
    }
    
    try {
      return GoogleMap(
        initialCameraPosition: initialPosition,
        markers: widget.markers,
        onMapCreated: (controller) {
          try {
            widget.onMapCreated(controller);
          } catch (e) {
            debugPrint('Error on map created: $e');
            if (mounted) {
              setState(() => _hasError = true);
            }
          }
        },
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        padding: EdgeInsets.only(bottom: mapBottomPadding),
        onTap: (_) {
          if (widget.onMapTap != null) widget.onMapTap!();
        },
      );
    } catch (e) {
      debugPrint('Error creating GoogleMap: $e');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _hasError = true);
        }
      });
      return const Center(child: CircularProgressIndicator());
    }
  }
}
