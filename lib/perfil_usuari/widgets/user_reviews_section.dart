import 'package:flutter/material.dart';
import '../entities/user_reviews_response.dart';
import '../widgets/user_review_card.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import '../screens/user_received_reviews_screen.dart';

class UserReviewsSection extends StatelessWidget {
  final UserReviewsResponse response;
  final String userId;

  const UserReviewsSection({
    super.key,
    required this.response,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (response.count == 0) {
      return Text(l10n.noReviewsYet);
    }

    final reviewsToShow = response.reviews.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ⭐ Media + contador
        Row(
          children: [
            const Icon(Icons.star, color: Colors.amber),
            const SizedBox(width: 6),
            Text(
              response.averageScore.toStringAsFixed(1),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              l10n.reviewsCount(response.count),
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Lista (máx. 3)
        ...reviewsToShow.map(
          (rev) => UserReviewCard(review: rev),
        ),

        // CTA ver todas
        if (response.count > 3)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UserReceivedReviewsScreen(
                      userId: userId,
                      baseUrl: "https://tuapi.com", // reemplaza por tu baseUrl real
                    ),
                  ),
                );
              },
              child: Text(l10n.viewAllReviews),
            ),
          ),
      ],
    );
  }
}
