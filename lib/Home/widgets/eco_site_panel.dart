import 'package:flutter/material.dart';
import 'package:peskaos_front/locations.dart' as locations;
import 'package:peskaos_front/l10n/app_localizations.dart';

typedef TranslateKey = String Function(BuildContext, String);

class EcoSitePanel extends StatelessWidget {
  final locations.RecyclingPoint? selectedSite;
  final VoidCallback onClose;
  final Function(double, double) openGoogleMapsDirections;
  final TranslateKey translateKey;

  const EcoSitePanel({
    super.key,
    required this.selectedSite,
    required this.onClose,
    required this.openGoogleMapsDirections,
    required this.translateKey,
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
                    //Añadir pantalla de más información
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
}
