import 'dart:convert';
import 'package:http/http.dart' as http;
import '../entities/user_review.dart';
import '../entities/user_reviews_response.dart';
import '../../session_manager.dart';

class UserReviewsService {
  final String baseUrl;
  UserReviewsService(this.baseUrl);

  Future<UserReviewsResponse> getUserReviews(String userId) async {
    final url = Uri.parse(
      '$baseUrl/api/users/$userId/valorations/received',
    );

    final res = await SessionManager.getWithAuth(url.toString());

    if (res.statusCode != 200) {
      throw Exception('Error al obtener valoraciones');
    }

    final jsonBody = jsonDecode(res.body);

    if (jsonBody['success'] != true) {
      throw Exception('Respuesta inválida del servidor');
    }

    final List data = jsonBody['data'] ?? [];

    final reviews = data.map((item) {
      final author = item['author'];

      return UserReview(
        reviewerId: author['uid'],
        reviewerName:
            '${author['name'] ?? ''} ${author['surname'] ?? ''}'.trim(),
        comment: item['comment'] ?? '',
        score: (item['score'] ?? 0).toDouble(),
        // El backend no envía fecha
        date: DateTime.now(),
      );
    }).toList();

    return UserReviewsResponse(
      count: jsonBody['count'] ?? reviews.length,
      averageScore:
          (jsonBody['average_score'] ?? 0).toDouble(),
      reviews: reviews,
    );
  }
}
