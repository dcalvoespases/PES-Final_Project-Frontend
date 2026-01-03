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

  @override
  void didUpdateWidget(MapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Si hay un punto seleccionado nuevo, animar la cámara
    if (widget.selectedPoint != null && 
        oldWidget.selectedPoint != widget.selectedPoint &&
        widget.controller != null) {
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
    }
  }

  @override
  Widget build(BuildContext context) {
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
    
    return GoogleMap(
      initialCameraPosition: initialPosition,
      markers: widget.markers,
      onMapCreated: widget.onMapCreated,
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
      padding: EdgeInsets.only(bottom: mapBottomPadding),
      onTap: (_) {
        if (widget.onMapTap != null) widget.onMapTap!();
      },
    );
  }
}
