import 'dart:convert';
import 'package:http/http.dart' as http;

class UserActionsService {
  final String baseUrl;

  UserActionsService({required this.baseUrl});

  /// Reportar a un usuario
  Future<void> reportUser(String userId, String reason) async {
    final url = Uri.parse('$baseUrl/users/$userId/report');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'reason': reason}),
    );

    if (response.statusCode != 200) {
      throw Exception('Error reportando usuario: ${response.body}');
    }
  }

  /// Bloquear a un usuario
  Future<void> blockUser(String userId) async {
    final url = Uri.parse('$baseUrl/users/$userId/block');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Error bloqueando usuario: ${response.body}');
    }
  }
}
