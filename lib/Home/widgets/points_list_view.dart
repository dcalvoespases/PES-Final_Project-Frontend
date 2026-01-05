import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peskaos_front/locations.dart' as locations;
import 'package:peskaos_front/l10n/app_localizations.dart';

typedef TranslateKey = String Function(BuildContext, String);

class PointsListView extends StatelessWidget {
  final List<locations.RecyclingPoint> points;
  final Function(locations.RecyclingPoint) onPointTap;
  final TranslateKey translateKey;

  const PointsListView({
    required this.points, required this.onPointTap, required this.translateKey, super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.noRecyclingPoints,
              style: GoogleFonts.montserrat(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      itemCount: points.length,
      itemBuilder: (context, index) {
        final point = points[index];
        return _buildPointCard(context, point);
      },
    );
  }

  Widget _buildPointCard(BuildContext context, locations.RecyclingPoint point) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.15),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: () => onPointTap(point),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4E8138).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.location_on,
                      color: Color(0xFF2D5A1E),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          point.name,
                          style: GoogleFonts.montserrat(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF14240F),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (point.equipment_type != null) ...[
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D5A1E),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              translateKey(context, point.equipment_type!),
                              style: GoogleFonts.montserrat(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: Colors.grey,
                  ),
                ],
              ),
              // Mostrar distancia y horario
              if (point.distance_km != null || point.schedule != null) ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (point.distance_km != null) ...[
                      const Icon(
                        Icons.near_me,
                        size: 16,
                        color: Color(0xFF2D5A1E),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${point.distance_km!.toStringAsFixed(2)} km',
                        style: GoogleFonts.montserrat(
                          fontSize: 13,
                          color: const Color(0xFF2D5A1E),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (point.schedule != null) ...[
                        const SizedBox(width: 16),
                        Container(
                          width: 1,
                          height: 16,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(width: 16),
                      ],
                    ],
                    if (point.schedule != null) ...[
                      const Icon(
                        Icons.access_time,
                        size: 16,
                        color: Color(0xFF424242),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          point.schedule!,
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            color: const Color(0xFF424242),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
