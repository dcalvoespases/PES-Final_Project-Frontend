import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../../core/network/api_config.dart';
import '../../../session_manager.dart';
import 'models/reward_model.dart';

class RewardsPublishService {
  const RewardsPublishService();

  Future<String?> _getToken() async {
    var token = await SessionManager.getToken();
    if (token != null) return token;

    try {
      const storage = FlutterSecureStorage();
      final cached = await storage.read(key: 'jwt_token');
      if (cached != null) {
        await SessionManager.saveToken(cached);
        return cached;
      }
    } catch (_) {
      // ignore cache read issues
    }
    return null;
  }

  Future<RewardModel> createReward({
    required String title,
    required String description,
    required String content,
    required int pointsPrice,
    File? imageFile,
  }) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('No authenticated session found');
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/api/publications/rewards');
    final request = http.MultipartRequest('POST', url)
      ..headers['Authorization'] = 'Bearer $token'
      ..fields['title'] = title
      ..fields['description'] = description
      ..fields['content'] = content
      ..fields['pointsPrice'] = pointsPrice.toString();

    if (imageFile != null) {
      final bytes = await imageFile.readAsBytes();
      if (bytes.length < 4) {
        throw Exception('La imagen seleccionada no es válida');
      }

      final isJpeg = bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF;
      final isPng =
          bytes[0] == 0x89 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x4E &&
          bytes[3] == 0x47;
      if (!isJpeg && !isPng) {
        throw Exception('Solo se permiten imágenes JPEG o PNG');
      }

      final fileName = imageFile.path
          .split(Platform.isWindows ? '\\' : '/')
          .last;
      final mediaType = isJpeg
          ? MediaType('image', 'jpeg')
          : MediaType('image', 'png');

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: fileName,
          contentType: mediaType,
        ),
      );
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final body = jsonDecode(response.body);
      final data = body is Map && body['data'] != null ? body['data'] : body;
      if (data is Map<String, dynamic>) {
        return RewardModel.fromJson(data);
      }
      throw Exception('Respuesta inesperada del servidor');
    }

    throw Exception(
      'Error al crear reward: ${response.statusCode} ${response.body}',
    );
  }
}
