import 'dart:convert';
import 'package:http/http.dart' as http;
import '../entities/user.dart';

class UserService {
  final String baseUrl;

  UserService(this.baseUrl);

  Future<User> getPublicUserById(String userId) async {
    final url = Uri.parse('$baseUrl/api/users/$userId/public');

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Error HTTP ${response.statusCode}');
    }

    final Map<String, dynamic> jsonBody = jsonDecode(response.body);

    if (jsonBody['success'] != true) {
      throw Exception(jsonBody['message'] ?? 'Error en la respuesta del servidor');
    }

    final data = jsonBody['data'];

    return User(
      uid: data['uid'],
      name: data['name'],
      surname: data['surname'],
      username: data['username'],
      profilePicture: data['profile_picture'],
      valorationsScore: (data['valorations_score'] ?? 0).toDouble(),
    );
  }
}
