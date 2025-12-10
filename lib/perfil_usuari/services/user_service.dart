import 'dart:convert';
import 'package:http/http.dart' as http;
import '../entities/user.dart';

class UserService {
  final String baseUrl;
  UserService(this.baseUrl);

  Future<User> getUserById(String userId) async {
    final url = Uri.parse('$baseUrl/users/$userId');

    final res = await http.get(url);

    if (res.statusCode != 200) {
      throw Exception('Error al obtener datos del usuario');
    }

    final jsonBody = jsonDecode(res.body);

    if (jsonBody["success"] != true) {
      throw Exception(jsonBody["message"] ?? 'Error en la respuesta del servidor');
    }

    final data = jsonBody["data"];

    return User(
      id: data["id"],
      name: data["name"],
      username: data["username"],
      photoUrl: data["photoUrl"],
      rating: (data["rating"] ?? 0).toDouble(),
    );
  }
}
