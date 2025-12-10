import 'package:flutter/material.dart';
import '../entities/user_review.dart';
import '../services/user_reviews_service.dart';

class UserReviewsController extends ChangeNotifier {
  final UserReviewsService reviewsService;

  UserReviewsController(this.reviewsService);

  List<UserReview> reviews = [];
  bool isLoading = false;
  String? error;

  Future<void> loadReviews(String userId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      reviews = await reviewsService.getUserReviews(userId);
    } catch (e) {
      error = e.toString();
      reviews = [];
    }

    isLoading = false;
    notifyListeners();
  }
}
