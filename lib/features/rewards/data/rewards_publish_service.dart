import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../../core/network/api_config.dart';
import '../../authentication/data/datasources/auth_local_data_source.dart';
import 'models/reward_model.dart';

class RewardsPublishService {
  final AuthLocalDataSource authLocalDataSource;

  const RewardsPublishService({required this.authLocalDataSource});

  Future<String?> _getToken() async {
    final tokenModel = await authLocalDataSource.getCachedToken();
    return tokenModel?.token;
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

  Future<RewardModel> updateReward({
    required String rewardId,
    required String title,
    required String description,
    required String content,
    required int pointsPrice,
    String? existingImageUrl,
    File? imageFile,
    bool removeImage = false,
  }) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('No authenticated session found');
    }

    final url = Uri.parse(
      '${ApiConfig.baseUrl}/api/publications/rewards/$rewardId/body',
    );

    debugPrint('🔵 updateReward');
    debugPrint('   URL: $url');
    debugPrint('   title: $title');
    debugPrint('   description: $description');
    debugPrint('   content: $content');
    debugPrint('   pointsPrice: $pointsPrice');
    if (existingImageUrl != null) {
      debugPrint('   existingImageUrl (se conserva si no hay nueva imagen): $existingImageUrl');
    }

    // Siempre enviar multipart (el middleware está en la ruta y lo requiere)
    // Si no hay imagen nueva: NO adjuntar campo 'file' (solo campos)
    // Si hay imagen nueva: adjuntar 'file' con la imagen
    debugPrint('   -> Enviando multipart');
    
    final request = http.MultipartRequest('PATCH', url)
      ..headers['Authorization'] = 'Bearer $token'
      ..fields['title'] = title
      ..fields['description'] = description
      ..fields['content'] = content
      ..fields['pointsPrice'] = pointsPrice.toString();

    // Señal para eliminar imagen existente si no se adjunta una nueva
    if (imageFile == null && removeImage) {
      debugPrint('   removeImage=true (sin nueva imagen)');
      request.fields['removeImage'] = 'true';
    }

    if (imageFile != null) {
      debugPrint('   adjuntando imagen: ${imageFile.path}');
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

      final filename = imageFile.path
          .split(Platform.isWindows ? '\\' : '/')
          .last;
      final mediaType = isJpeg
          ? MediaType('image', 'jpeg')
          : MediaType('image', 'png');

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: filename,
          contentType: mediaType,
        ),
      );
    } else {
      debugPrint('   sin imagen nueva (solo actualizando campos de texto)');
    }

    final streamed = await request.send();
    debugPrint('   -> status preliminar: ${streamed.statusCode}');
    final response = await http.Response.fromStream(streamed);
    debugPrint('   <- status: ${response.statusCode}');
    debugPrint('   <- body: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      final body = jsonDecode(response.body);
      final data = body is Map && body['data'] != null ? body['data'] : body;
      if (data is Map<String, dynamic>) {
        return RewardModel.fromJson(data);
      }
      throw Exception('Respuesta inesperada del servidor');
    }

    throw Exception(
      'Error al actualizar reward: ${response.statusCode} ${response.body}',
    );
  }

  Future<void> deleteReward(String rewardId) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('No authenticated session found');
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/api/publications/$rewardId');

    final response = await http.delete(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(
        'Error al eliminar reward: ${response.statusCode} ${response.body}',
      );
    }
  }
}
