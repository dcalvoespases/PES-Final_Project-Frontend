import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapView extends StatelessWidget {
  final GoogleMapController? controller;
  final Set<Marker> markers;
  final Function(dynamic) onMarkerTap;
  final Function(GoogleMapController) onMapCreated;
  final dynamic currentPosition;

  const MapView({
    super.key,
    required this.markers,
    required this.onMarkerTap,
    required this.onMapCreated,
    required this.currentPosition,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return GoogleMap(
      initialCameraPosition: currentPosition != null
          ? CameraPosition(
              target: LatLng(currentPosition.latitude, currentPosition.longitude),
              zoom: 14,
            )
          : const CameraPosition(target: LatLng(0, 0), zoom: 2),
      markers: markers.map(
        (m) => m.copyWith(onTapParam: () => onMarkerTap(m)),
      ).toSet(),
      onMapCreated: onMapCreated,
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
    );
  }
}
