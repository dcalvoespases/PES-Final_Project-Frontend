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
      print('DEBUG [UserReviewsService]: Processing review item: $item');
      final author = item['author'] as Map<String, dynamic>?;
      print('DEBUG [UserReviewsService]: Author data: $author');
      print('DEBUG [UserReviewsService]: Author keys: ${author?.keys.toList()}');

      // Construir el nombre del revisor
      String reviewerName = 'Usuario anónimo';
      if (author != null) {
        final name = author['name']?.toString().trim() ?? '';
        final surname = author['surname']?.toString().trim() ?? '';
        final username = author['username']?.toString().trim() ?? '';
        final uid = author['uid']?.toString() ?? '';
        
        print('DEBUG [UserReviewsService]: uid=$uid, name="$name", surname="$surname", username="$username"');
        
        // Intentar usar nombre completo, si no username, si no uid, si no anónimo
        final fullName = '$name $surname'.trim();
        if (fullName.isNotEmpty) {
          reviewerName = fullName;
        } else if (username.isNotEmpty) {
          reviewerName = username;
        } else if (uid.isNotEmpty) {
          reviewerName = 'Usuario $uid';
        }
      }
      
      print('DEBUG [UserReviewsService]: Final reviewerName: "$reviewerName"');

      return UserReview(
        reviewerId: author?['uid']?.toString() ?? '',
        reviewerName: reviewerName,
        comment: item['comment']?.toString() ?? '',
        score: (item['score'] is num) ? (item['score'] as num).toDouble() : 0.0,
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
