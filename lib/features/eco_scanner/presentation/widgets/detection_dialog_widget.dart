import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/waste_detection_response.dart';
import 'container_card_widget.dart';
import 'stat_card_widget.dart';

class DetectionDialogWidget extends StatelessWidget {
  final WasteDetectionResponse result;
  final Uint8List? imageBytes;
  final Function(String) getLocalizedName;

  const DetectionDialogWidget({required this.result, required this.imageBytes, required this.getLocalizedName, super.key,
  });

  @override
  Widget build(BuildContext context) {
    final hasWaste = result.hasWaste;
    final confidence = result.confidence != null
        ? (result.confidence! * 100).toStringAsFixed(1)
        : '0';
    final count = result.count ?? 0;
    final items = result.items ?? [];

    const containerColors = {
      'PlasticContainer': Color(0xFFFFD700),
      'GlassContainer': Color(0xFF90EE90),
      'PaperContainer': Color.fromARGB(255, 17, 0, 205),
      'OrganicContainer': Color.fromARGB(255, 143, 86, 1),
      'MetalContainer': Color(0xFFC0C0C0),
      'ElectricContainer': Color.fromARGB(255, 245, 21, 21),
      'TextileContainer'  : Color.fromARGB(255, 255, 106, 0),
      'Unrecyclable' : Color(0xFF808080),
    };

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: Colors.transparent,
      child: SingleChildScrollView(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Container(
                decoration: BoxDecoration(
                  color: hasWaste ? const Color(0xFFFFF3E0) : const Color(0xFFE8F5E9),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      hasWaste ? Icons.warning_rounded : Icons.check_circle,
                      color: hasWaste ? Colors.orange[800] : const Color(0xFF1B5E20),
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        hasWaste
                            ? AppLocalizations.of(context)!.detectionTitle
                            : AppLocalizations.of(context)!.noWasteDetected,
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: hasWaste
                              ? Colors.orange[900]
                              : const Color(0xFF1B5E20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image
                    if (imageBytes != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(
                          imageBytes!,
                          height: 140,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Stats
                    Row(
                      children: [
                        Expanded(
                          child: StatCardWidget(
                            icon: Icons.trending_up,
                            label: AppLocalizations.of(context)!.confidence,
                            value: '$confidence%',
                            color: const Color(0xFF1B5E20),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: StatCardWidget(
                            icon: Icons.layers,
                            label:
                                AppLocalizations.of(context)!.itemsDetected,
                            value: '$count',
                            color: const Color(0xFF2196F3),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Containers
                    if (items.isNotEmpty) ...[
                      Text(
                        AppLocalizations.of(context)!.containers,
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 10),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return ContainerCardWidget(
                            className: item.className ?? 'Unknown',
                            confidence: item.confidence != null
                                ? (item.confidence! * 100).toStringAsFixed(1)
                                : '0',
                            containerColors: containerColors,
                            getLocalizedName: getLocalizedName,
                          );
                        },
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.noWasteDetected,
                          style: GoogleFonts.montserrat(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Footer
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                  label: Text(
                    AppLocalizations.of(context)!.close,
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B5E20),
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
