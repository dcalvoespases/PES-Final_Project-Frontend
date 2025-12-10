import 'dart:convert';
import 'package:http/http.dart' as http;
import '../entities/user_review.dart';

class UserReviewsService {
  final String baseUrl;
  UserReviewsService(this.baseUrl);

  Future<List<UserReview>> getUserReviews(String userId) async {
    final url = Uri.parse('$baseUrl/reviews/user/$userId');

    final res = await http.get(url);

    if (res.statusCode != 200) {
      throw Exception('Error al obtener valoraciones del usuario');
    }

    final jsonBody = jsonDecode(res.body);

    if (jsonBody["success"] != true) {
      throw Exception(jsonBody["message"] ?? 'Error en la respuesta del servidor');
    }

    final List data = jsonBody["data"];

    return data.map((item) {
      return UserReview(
        reviewerId: item["reviewer_id"],
        reviewerName: item["reviewer_name"],
        comment: item["comment"] ?? "",
        score: (item["score"] ?? 0).toDouble(),
        date: DateTime.parse(item["date"]),
      );
    }).toList();
  }
}
