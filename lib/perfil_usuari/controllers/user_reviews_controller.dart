import 'package:flutter/material.dart';
import '../services/user_reviews_service.dart';
import '../entities/user_reviews_response.dart';

class UserReviewsController extends ChangeNotifier {
  final String baseUrl;
  UserReviewsResponse? response;
  bool isLoading = false;
  String? error;

  UserReviewsController({required this.baseUrl});

  Future<void> loadReviews(String userId) async {
    try {
      isLoading = true;
      error = null;
      notifyListeners();

      response = await UserReviewsService(baseUrl).getUserReviews(userId);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
