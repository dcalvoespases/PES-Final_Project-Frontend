import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../features/authentication/data/datasources/auth_local_data_source.dart';
import '../../domain/entities/waste_detection_response.dart';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http_parser/http_parser.dart';

abstract class DetectRemoteDataSource {
  Future<WasteDetectionResponse> detect(Uint8List imageBytes, {String? filename});
}

class DetectRemoteDataSourceImpl implements DetectRemoteDataSource {
  final http.Client client;
  final String baseUrl;
  final AuthLocalDataSource authLocalDataSource; // 🆕 Para obtener JWT
  final String apiKey;
  DetectRemoteDataSourceImpl({
    required this.client,
    required this.baseUrl,
    required this.authLocalDataSource,
    this.apiKey = '',
  });

  @override
  Future<WasteDetectionResponse> detect(Uint8List imageBytes, {String? filename}) async {
    final uri = Uri.parse('$baseUrl/api/detect/recycling');
    final request = http.MultipartRequest('POST', uri);

    final multipart = http.MultipartFile.fromBytes(
      'image',
      imageBytes,
      filename: filename ?? 'capture.jpg',
      contentType: MediaType('image', 'jpeg'),
    );
    request.files.add(multipart);

    debugPrint('[DetectRemote] Sending detection request to $uri (bytes=${imageBytes.length})');

    try {
      // Si hay apiKey configurada en DI, usarla (cabecera x-api-key)
      if (apiKey.isNotEmpty) {
        request.headers['x-api-key'] = apiKey;
        debugPrint('[DetectRemote] Using x-api-key (first 12): ${apiKey.substring(0, apiKey.length>12?12:apiKey.length)}');
      } else {
        // Obtener JWT del almacenamiento local y usar Bearer si existe
        final tokenModel = await authLocalDataSource.getCachedToken();
        if (tokenModel != null) {
          request.headers['Authorization'] = 'Bearer ${tokenModel.token}';
          debugPrint('[DetectRemote] Using JWT token: ${tokenModel.token.substring(0, 20)}...');
        }
      }

      final streamed = await request.send();
      final resp = await http.Response.fromStream(streamed);

      debugPrint('[DetectRemote] Response status: ${resp.statusCode}');
      debugPrint('[DetectRemote] Response body: ${resp.body}');

      if (resp.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(resp.body) as Map<String, dynamic>;
        return WasteDetectionResponse.fromJson(body['data']);
      } else {
        // Try to extract server message if available
        String msg = 'Detection failed (${resp.statusCode})';
        try {
          final Map<String, dynamic> err = json.decode(resp.body) as Map<String, dynamic>;
          if (err.containsKey('message') && err['message'] is String && (err['message'] as String).isNotEmpty) {
            msg = err['message'] as String;
          } else if (err.containsKey('error') && err['error'] is String) {
            msg = err['error'] as String;
          }
        } catch (_) {
          // ignore parse errors and keep default msg
        }

        if (resp.statusCode == 401) {
          throw Exception(msg.isNotEmpty ? msg : 'Unauthorized');
        } else if (resp.statusCode == 503) {
          throw Exception(msg.isNotEmpty ? msg : 'Servicio de detección no disponible');
        } else {
          throw Exception(msg);
        }
      }
    } catch (e, st) {
      debugPrint('[DetectRemote] Error: $e\n$st');
      rethrow;
    }
  }
}
