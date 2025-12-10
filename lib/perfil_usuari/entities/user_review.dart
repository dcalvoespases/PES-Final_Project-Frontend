class UserReview {
  final String reviewerId;
  final String reviewerName;
  final String comment;
  final double score;
  final DateTime date;

  UserReview({
    required this.reviewerId,
    required this.reviewerName,
    required this.comment,
    required this.score,
    required this.date,
  });
}
