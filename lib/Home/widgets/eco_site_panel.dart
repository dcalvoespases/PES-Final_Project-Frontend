import 'package:flutter/material.dart';

class EcoSitePanel extends StatelessWidget {
  final dynamic selectedSite;
  final VoidCallback onClose;
  final Function(double, double) openGoogleMapsDirections;

  const EcoSitePanel({
    super.key,
    required this.selectedSite,
    required this.onClose,
    required this.openGoogleMapsDirections,
  });

  @override
  Widget build(BuildContext context) {
    if (selectedSite == null) return const SizedBox.shrink();

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.all(16),
        color: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(selectedSite["name"] ?? ""),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => openGoogleMapsDirections(
                selectedSite["lat"], selectedSite["lng"]
              ),
              child: const Text("Cómo llegar"),
            ),
            TextButton(
              onPressed: onClose,
              child: const Text("Cerrar"),
            ),
          ],
        ),
      ),
    );
  }
}
