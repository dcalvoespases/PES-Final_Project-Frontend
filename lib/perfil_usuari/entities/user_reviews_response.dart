import 'user_review.dart';

class UserReviewsResponse {
  final int count;
  final double averageScore;
  final List<UserReview> reviews;

  UserReviewsResponse({
    required this.count,
    required this.averageScore,
    required this.reviews,
  });
}
