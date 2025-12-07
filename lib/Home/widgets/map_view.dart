import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapView extends StatelessWidget {
  final GoogleMapController? controller;
  final Set<Marker> markers;
  final Function(GoogleMapController) onMapCreated;
  final VoidCallback? onMapTap;
  final dynamic currentPosition;

  const MapView({
    super.key,
    required this.markers,
    required this.onMapCreated,
    required this.currentPosition,
    required this.controller,
    this.onMapTap,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final mapBottomPadding = bottomPadding > 0 ? bottomPadding + 6.0 : 80.0;
    
    return GoogleMap(
      initialCameraPosition: currentPosition != null
          ? CameraPosition(
              target: LatLng(currentPosition.latitude, currentPosition.longitude),
              zoom: 14,
            )
          : const CameraPosition(target: LatLng(41.3891111, 2.11369445), zoom: 10),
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
