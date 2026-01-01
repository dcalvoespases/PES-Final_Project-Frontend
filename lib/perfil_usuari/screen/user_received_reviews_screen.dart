import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/user_reviews_controller.dart';
import '../entities/user_review.dart';
import '../widgets/user_review_card.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';

class UserReceivedReviewsScreen extends StatefulWidget {
  final String userId;
  final String baseUrl;

  const UserReceivedReviewsScreen({
    super.key,
    required this.userId,
    required this.baseUrl,
  });

  @override
  State<UserReceivedReviewsScreen> createState() =>
      _UserReceivedReviewsScreenState();
}

class _UserReceivedReviewsScreenState
    extends State<UserReceivedReviewsScreen> {
  late UserReviewsController reviewsCtrl;

  @override
  void initState() {
    super.initState();
    reviewsCtrl = UserReviewsController(baseUrl: widget.baseUrl);
    reviewsCtrl.loadReviews(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ChangeNotifierProvider<UserReviewsController>.value(
      value: reviewsCtrl,
      child: Consumer<UserReviewsController>(
        builder: (context, controller, _) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                l10n.allUserReviewsTitle, // Puedes renombrar a l10n.receivedUserReviewsTitle si quieres más claridad
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.all(20),
              child: controller.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : controller.error != null
                      ? Text(
                          '${l10n.errorLabel}: ${controller.error}',
                          style: const TextStyle(color: Colors.red),
                        )
                      : controller.response == null ||
                              controller.response!.reviews.isEmpty
                          ? Text(l10n.noReviewsYet)
                          : ListView.builder(
                              itemCount: controller.response!.reviews.length,
                              itemBuilder: (context, index) {
                                final review =
                                    controller.response!.reviews[index];
                                return UserReviewCard(review: review);
                              },
                            ),
            ),
          );
        },
      ),
    );
  }
}
