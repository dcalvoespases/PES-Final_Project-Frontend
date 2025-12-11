import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../entities/user_review.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';

class UserReviewsList extends StatelessWidget {
  final List<UserReview> reviews;

  const UserReviewsList({super.key, required this.reviews});

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return Text(AppLocalizations.of(context)!.noReviewsYet);
    }

    return Column(
      children: reviews.map((rev) {
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // cabecera revisor + puntuación
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    rev.reviewerName,
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        rev.score.toStringAsFixed(1),
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 8),
              Text(
                rev.comment,
                style: GoogleFonts.montserrat(
                  fontSize: 15,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 6),
              Text(
                "${rev.date.day}/${rev.date.month}/${rev.date.year}",
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
