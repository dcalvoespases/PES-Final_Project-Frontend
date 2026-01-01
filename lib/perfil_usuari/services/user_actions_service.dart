import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class UserActionsService {
  static const String _baseUrl = 'https://tu-api.com/api';
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;

  UserActionsService({http.Client? client})
      : _client = client ?? http.Client();

  Future<void> reportUser({
    required String userId,
    required String reason,
    String? description,
  }) async {
    final uri = Uri.parse('$_baseUrl/users/report/$userId');

    final payload = <String, dynamic>{
      'reason': reason,
      if (description != null && description.isNotEmpty)
        'description': description,
    };

    try {
      final response = await _client
          .post(
            uri,
            headers: await _headers(),
            body: jsonEncode(payload),
          )
          .timeout(_timeout);

      if (response.statusCode == 201) {
        return;
      }

      _throwForStatus(response);
    } on SocketException {
      throw Exception('Sin conexión a internet');
    } on HttpException {
      throw Exception('Error HTTP');
    } on FormatException {
      throw Exception('Respuesta inválida del servidor');
    }
  }

  Future<Map<String, String>> _headers() async {
    // Aquí entra auth real si existe
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      // 'Authorization': 'Bearer $token',
    };
  }

  Never _throwForStatus(http.Response response) {
    switch (response.statusCode) {
      case 400:
        throw Exception('400 Bad Request');
      case 401:
        throw Exception('401 Unauthorized');
      case 404:
        throw Exception('404 Not Found');
      case 500:
        throw Exception('500 Internal Server Error');
      default:
        throw Exception(
          'Unexpected error (${response.statusCode})',
        );
    }
  }

  void dispose() {
    _client.close();
  }
}
