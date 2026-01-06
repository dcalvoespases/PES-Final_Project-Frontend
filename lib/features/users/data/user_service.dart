import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/di/injection_container.dart' as di;
import '../../../core/network/api_config.dart';
import '../../authentication/data/datasources/auth_local_data_source.dart';

class UserService {
  const UserService();

  Future<String?> _getToken() async {
    try {
      final localDataSource = di.sl<AuthLocalDataSource>();
      final tokenModel = await localDataSource.getCachedToken();
      return tokenModel?.token;
    } catch (e) {
      debugPrint('Error getting token (UserService): $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> getMe() async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('No authentication token found');
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/api/users/me');
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is Map && data.containsKey('data')) {
        return Map<String, dynamic>.from(data['data'] as Map);
      }
      return Map<String, dynamic>.from(data as Map);
    }

    throw Exception('Failed to fetch /api/users/me: ${response.statusCode}');
  }
}
