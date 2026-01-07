import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../perfil_usuari/screen/institution_profile_screen.dart';
import '../../domain/entities/reward.dart';

class RewardCardWidget extends StatelessWidget {
  final Reward reward;
  final bool isRedeemed;
  final VoidCallback onTap;

  const RewardCardWidget({
    required this.reward,
    required this.isRedeemed,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final String? heroImage = reward.imageUrls.isNotEmpty
        ? reward.imageUrls.first
        : null;

    return GestureDetector(
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 📷 Imagen (expandida)
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                    child: Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          color: Colors.grey[200],
                          child: heroImage != null
                              ? (() {
                                  if (heroImage.startsWith('assets/') ||
                                      heroImage.contains(
                                        'via.placeholder.com',
                                      )) {
                                    return Image.asset(
                                      'assets/images/ecomap_logo.png',
                                      fit: BoxFit.cover,
                                    );
                                  }
                                  return Image.network(
                                    heroImage,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Center(
                                      child: Icon(
                                        Icons.image_not_supported,
                                        color: Colors.grey[400],
                                        size: 36,
                                      ),
                                    ),
                                  );
                                })()
                              : Center(
                                  child: Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey[400],
                                    size: 36,
                                  ),
                                ),
                        ),
                        // Badge de disponibilidad
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: (reward.available && !isRedeemed
                                      ? const Color(0xFF4E8138)
                                      : Colors.red)
                                  .withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  (reward.available && !isRedeemed)
                                      ? Icons.check
                                      : Icons.cancel,
                                  size: 12,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isRedeemed
                                      ? AppLocalizations.of(context)!
                                          .alreadyRedeemed
                                      : (reward.available
                                          ? AppLocalizations.of(context)!
                                              .available
                                          : AppLocalizations.of(context)!
                                              .notAvailable),
                                  style: GoogleFonts.montserrat(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 📝 Contenido (información)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nombre del reward
                      Text(
                        reward.name,
                        style: GoogleFonts.montserrat(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),

                      // Descripción corta
                      Text(
                        reward.description,
                        style: GoogleFonts.montserrat(
                          fontSize: 11,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),

                      // Institución y EcoPoints en la parte inferior
                      Row(
                        children: [
                          // Institución (si existe) - clickeable para ver perfil
                          if (reward.institutionName != null &&
                              reward.institutionName!.isNotEmpty) ...[
                            const Icon(
                              Icons.business,
                              size: 14,
                              color: Colors.black,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: GestureDetector(
                                onTap: reward.institutionId != null
                                    ? () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                InstitutionProfileScreen(
                                              institutionId:
                                                  reward.institutionId!,
                                            ),
                                          ),
                                        );
                                      }
                                    : null,
                                child: Text(
                                  reward.institutionName!,
                                  style: GoogleFonts.montserrat(
                                    color: reward.institutionId != null
                                        ? Colors.blue
                                        : Colors.black,
                                    fontSize: 12,
                                    decoration: reward.institutionId != null
                                        ? TextDecoration.underline
                                        : TextDecoration.none,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          if (reward.institutionName == null ||
                              reward.institutionName!.isEmpty)
                            const Spacer(),

                          // EcoPoints con icono
                          const Icon(
                            Icons.eco,
                            size: 14,
                            color: Color(0xFF1B5E20),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${reward.ecoPoints}',
                            style: GoogleFonts.montserrat(
                              color: const Color(0xFF1B5E20),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Rating (si existe)
                          if (reward.rating != null) ...[
                            const Icon(
                              Icons.star,
                              size: 14,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${reward.rating}',
                              style: GoogleFonts.montserrat(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
