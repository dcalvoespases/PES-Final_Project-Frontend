import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:peskaos_front/locations.dart' as locations;

class MapView extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final mapBottomPadding = bottomPadding > 0 ? bottomPadding + 6.0 : 80.0;
    
    // Determinar la posición inicial: punto seleccionado > ubicación actual > Barcelona por defecto
    CameraPosition initialPosition;
    if (selectedPoint != null) {
      initialPosition = CameraPosition(
        target: LatLng(selectedPoint!.latitude, selectedPoint!.longitude),
        zoom: 16,
      );
    } else if (currentPosition != null) {
      initialPosition = CameraPosition(
        target: LatLng(currentPosition.latitude, currentPosition.longitude),
        zoom: 14,
      );
    } else {
      initialPosition = const CameraPosition(
        target: LatLng(41.3891111, 2.11369445), 
        zoom: 10,
      );
    }
    
    return GoogleMap(
      initialCameraPosition: initialPosition,
      markers: markers,
      onMapCreated: onMapCreated,
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
      padding: EdgeInsets.only(bottom: mapBottomPadding),
      onTap: (_) {
        if (onMapTap != null) onMapTap!();
      },
    );
  }
}
