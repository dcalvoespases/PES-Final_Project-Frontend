import 'package:flutter/material.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import 'package:peskaos_front/locations.dart' as locations;

typedef TranslateKey = String Function(BuildContext, String);

class EcoSitePanel extends StatelessWidget {
  final locations.RecyclingPoint? selectedSite;
  final VoidCallback onClose;
  final Function(double, double) openGoogleMapsDirections;
  final TranslateKey translateKey;

  const EcoSitePanel({
    required this.selectedSite, required this.onClose, required this.openGoogleMapsDirections, required this.translateKey, super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (selectedSite == null) return const SizedBox.shrink();

    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final cardBottomPosition = bottomPadding > 0 ? 25.0 + bottomPadding + 6.0 : 135.0;

    return Positioned(
      bottom: cardBottomPosition,
      left: 16,
      right: 52,
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF38A83F),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.recycling,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedSite!.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          selectedSite!.equipment_type != null 
                            ? translateKey(context, selectedSite!.equipment_type!)
                            : 'Tipo desconocido',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: onClose,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    _showDetailDialog(context);
                  },
                  icon: const Icon(Icons.info_outline),
                  label: Text(AppLocalizations.of(context)!.seeMoreInfo),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF38A83F),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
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

  void _showDetailDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        contentPadding: EdgeInsets.zero,
        content: Container(
          width: MediaQuery.of(context).size.width * 0.85,
          constraints: const BoxConstraints(maxHeight: 500),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFF38A83F),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.recycling,
                      color: Colors.white,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        selectedSite!.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              // Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tipo
                      _buildInfoRow(
                        context,
                        Icons.category_outlined,
                        AppLocalizations.of(context)!.type,
                        selectedSite!.equipment_type != null 
                          ? translateKey(context, selectedSite!.equipment_type!)
                          : 'Tipo desconocido',
                      ),
                      const SizedBox(height: 16),
                      
                      // Ubicación
                      if (selectedSite!.api_location != null) ...[
                        _buildInfoRow(
                          context,
                          Icons.location_on_outlined,
                          AppLocalizations.of(context)!.locationLabel,
                          selectedSite!.api_location!,
                        ),
                        const SizedBox(height: 16),
                      ],
                      
                      // Distancia
                      if (selectedSite!.distance_km != null) ...[
                        _buildInfoRow(
                          context,
                          Icons.route,
                          AppLocalizations.of(context)!.distance,
                          '${selectedSite!.distance_km!.toStringAsFixed(2)} km',
                        ),
                        const SizedBox(height: 16),
                      ],
                      
                      // Horarios
                      if (selectedSite!.timetable != null && selectedSite!.timetable!.isNotEmpty) ...[
                        const Divider(),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              color: Color(0xFF38A83F),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              AppLocalizations.of(context)!.schedule,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...selectedSite!.timetable!.asMap().entries.map((entry) {
                          final index = entry.key;
                          final schedule = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(left: 28, bottom: 8),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF38A83F).withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${index + 1}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF38A83F),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  '${_formatTime(schedule.open_time)} - ${_formatTime(schedule.end_time)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF14240F),
                                    fontWeight: FontWeight.w600
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              ),
              // Footer con botón de direcciones
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      openGoogleMapsDirections(
                        selectedSite!.latitude,
                        selectedSite!.longitude,
                      );
                    },
                    icon: const Icon(Icons.directions),
                    label: Text(
                      AppLocalizations.of(context)!.getDirections,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4E8138),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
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

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: const Color(0xFF38A83F),
          size: 20,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color:Color(0xFF14240F),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatTime(String? time) {
    if (time == null || time.isEmpty) return '--:--';
    
    // Si tiene formato HH:MM:SS, extraer solo HH:MM
    if (time.contains(':')) {
      final parts = time.split(':');
      if (parts.length >= 2) {
        final hour = int.tryParse(parts[0]);
        final minute = int.tryParse(parts[1]);
        
        if (hour != null && minute != null) {
          return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
        }
      }
    }
    
    return time;
  }
}
