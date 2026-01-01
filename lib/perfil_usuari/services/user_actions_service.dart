import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class UserActionsService {
  static const String _baseUrl = 'https://tu-api.com/api';
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;

  UserActionsService({http.Client? client})
      : _client = client ?? http.Client();

  // ===== REPORT =====
  Future<void> reportUser({
    required String userId,
    required String reason,
    String? description,
  }) async {
    final uri = Uri.parse('$_baseUrl/users/report/$userId');

    final body = {
      'reason': reason,
      if (description != null && description.isNotEmpty)
        'description': description,
    };

    await _post(uri, body: body, successCode: 201);
  }

  // ===== BLOCK =====
  Future<void> blockUser({required String userId}) async {
    final uri = Uri.parse('$_baseUrl/users/block/$userId');
    await _post(uri, successCode: 200);
  }

  // ===== CORE HTTP =====
  Future<void> _post(
    Uri uri, {
    Map<String, dynamic>? body,
    required int successCode,
  }) async {
    try {
      final response = await _client
          .post(
            uri,
            headers: _headers(),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(_timeout);

      if (response.statusCode == successCode) return;

      _throwForStatus(response.statusCode);
    } on SocketException {
      throw Exception('Sin conexión a internet');
    }
  }

  Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      // 'Authorization': 'Bearer $token',
    };
  }

  Never _throwForStatus(int status) {
    switch (status) {
      case 400:
        throw Exception('400');
      case 401:
        throw Exception('401');
      case 404:
        throw Exception('404');
      case 409:
        throw Exception('409');
      case 500:
        throw Exception('500');
      default:
        throw Exception('Unexpected');
    }
  }

  void dispose() {
    _client.close();
  }
}
