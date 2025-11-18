import 'package:flutter/material.dart';
import 'EcoSite.dart'; // Importa tu clase EcoSite

class EcoSitePanel extends StatelessWidget {
  final EcoSite site;
  final VoidCallback onClose;

  const EcoSitePanel({
    Key? key,
    required this.site,
    required this.onClose,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double fontSizeTitle = 18;

    return DraggableScrollableSheet(
      initialChildSize: 0.3, // Tamaño inicial del panel
      minChildSize: 0.0,     // Permite cerrarlo deslizando hacia abajo
      maxChildSize: 0.8,     // Tamaño máximo al arrastrar hacia arriba
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            boxShadow: [
              BoxShadow(color: Colors.black26, blurRadius: 10),
            ],
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        site.name,
                        style: TextStyle(
                            fontSize: fontSizeTitle,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: onClose,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(site.type ?? 'Punto de reciclaje'),
                    Text(
                      site.isOpenNow() ? 'Abierto ahora' : 'Cerrado',
                      style: TextStyle(
                          color: site.isOpenNow() ? Colors.green : Colors.red),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (site.latitude != null && site.longitude != null)
                      ElevatedButton.icon(
                        onPressed: () {
                          // Implementa tu función de abrir Google Maps
                          openGoogleMapsDirections(
                              site.latitude!, site.longitude!);
                        },
                        icon: const Icon(Icons.directions),
                        label: const Text('Cómo llegar'),
                      ),
                    const SizedBox(width: 8),
                    if (site.phone != null)
                      ElevatedButton.icon(
                        onPressed: () {
                          // Implementa función llamar
                        },
                        icon: const Icon(Icons.phone),
                        label: const Text('Llamar'),
                      ),
                    const SizedBox(width: 8),
                    if (site.website != null)
                      ElevatedButton.icon(
                        onPressed: () {
                          // Implementa función abrir web
                        },
                        icon: const Icon(Icons.language),
                        label: const Text('Sitio web'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (site.schedule != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Horario:'),
                      ...List.generate(7, (i) {
                        final daySchedule = site.schedule!.weeklySchedule[i];
                        final dayNames = [
                          'Lunes',
                          'Martes',
                          'Miércoles',
                          'Jueves',
                          'Viernes',
                          'Sábado',
                          'Domingo'
                        ];
                        return Text(
                          '${
                            dayNames[i]
                          }: ${daySchedule.isNotEmpty ? daySchedule.join(', ') : 'Cerrado'}',
                        );
                      }),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Debes implementar esta función para abrir Google Maps
void openGoogleMapsDirections(double lat, double lng) {
  // Aquí puedes usar url_launcher para abrir Google Maps
}
