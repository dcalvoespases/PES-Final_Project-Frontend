import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:flutter/foundation.dart';
import '../../../../session_manager.dart';
import '../../../../core/network/api_config.dart';

class Reservation {
  final String reservationId;
  final String tradeId;
  final String clientId;
  final DateTime reservationDate;
  final bool confirmed;

  Reservation({
    required this.reservationId,
    required this.tradeId,
    required this.clientId,
    required this.reservationDate,
    required this.confirmed,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      reservationId: json['reservation_id'] ?? '',
      tradeId: json['trade_id'] ?? '',
      clientId: json['client_id'] ?? '',
      reservationDate: DateTime.parse(json['reservation_date'] ?? DateTime.now().toIso8601String()),
      confirmed: json['confirmed'] ?? false,
    );
  }
}

class TradeService {
  final Logger _logger = Logger();

  String _baseUrl() {
    return '${ApiConfig.baseUrl}/api';
  }

  /// Obtener el trade_id de una publicación
  Future<String> getTradeIdFromPublication(String publicationId) async {
    final token = await SessionManager.getToken();
    if (token == null) {
      throw Exception('No hay token de autenticación');
    }

    final url = Uri.parse('${_baseUrl()}/publications/trades/$publicationId');
    final headers = {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    };

    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final publicationData = data['data'];
          // Extraer trade_id del objeto trade
          if (publicationData['trade'] != null) {
            final tradeId = publicationData['trade']['trade_id'];
            if (tradeId != null) {
              _logger.i('Trade ID obtenido: $tradeId');
              return tradeId.toString();
            }
          }
          throw Exception('La publicación no tiene un trade asociado');
        } else {
          throw Exception('Respuesta inesperada del backend');
        }
      } else {
        _logger.e('HTTP ${response.statusCode}: ${response.body}');
        throw Exception('Error obteniendo trade: ${response.statusCode}');
      }
    } catch (e, st) {
      _logger.e('Error obteniendo trade_id: $e\n$st');
      rethrow;
    }
  }

  /// Crear una nueva reserva para un trade
  Future<void> createReservation(String tradeId) async {
    debugPrint('');
    debugPrint('═══════════════════════════════════════════════════════════');
    debugPrint('📝 CREANDO RESERVA EN EL BACKEND');
    debugPrint('═══════════════════════════════════════════════════════════');
    debugPrint('🎯 Trade ID: $tradeId');
    
    try {
      final url = Uri.parse('${_baseUrl()}/reservations/create');
      debugPrint('🌐 URL: $url');
      
      final body = json.encode({'tradeId': tradeId, 'trade_id': tradeId});
      debugPrint('📤 Body enviado: $body');
      
      final headers = await _getHeaders();
      debugPrint('📋 Headers enviados:');
      headers.forEach((key, value) {
        if (key == 'Authorization') {
          debugPrint('   $key: ${value.substring(0, 30)}...');
        } else {
          debugPrint('   $key: $value');
        }
      });
      
      final response = await http.post(
        url,
        headers: headers,
        body: body,
      );

      debugPrint('');
      debugPrint('📥 RESPUESTA DEL SERVIDOR:');
      debugPrint('   Status Code: ${response.statusCode}');
      debugPrint('   Body: ${response.body}');
      debugPrint('═══════════════════════════════════════════════════════════');

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to create reservation: ${response.statusCode}');
      }
      
      // Parsear la respuesta para ver qué devuelve el backend
      if (response.body.isNotEmpty) {
        try {
          final data = json.decode(response.body);
          debugPrint('');
          debugPrint('📦 DATOS DE LA RESERVA CREADA:');
          if (data is Map<String, dynamic>) {
            data.forEach((key, value) {
              debugPrint('   $key: $value');
            });
          }
          debugPrint('═══════════════════════════════════════════════════════════');
        } catch (e) {
          debugPrint('⚠️ No se pudo parsear la respuesta como JSON');
        }
      }
      
    } catch (e) {
      debugPrint('');
      debugPrint('❌ ERROR AL CREAR RESERVA: $e');
      debugPrint('═══════════════════════════════════════════════════════════');
      rethrow;
    }
  }

  /// Obtener EcoPoints del usuario actual
  Future<int> getUserEcoPoints() async {
    final token = await SessionManager.getToken();
    if (token == null) throw Exception('No hay token de autenticación');

    final url = Uri.parse('${_baseUrl()}/users/me');
    final headers = {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    };

    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final points = data['data']['points'] ?? 0;
          return points;
        } else {
          throw Exception('No se pudo obtener puntos del usuario');
        }
      } else {
        throw Exception('Error en backend: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al obtener EcoPoints: $e');
    }
  }

  Future<String?> getTradeIdFromPublication(String publicationId) async {
    try {
      final url = Uri.parse('${_baseUrl()}/publications/trades/$publicationId');
      debugPrint('🌐 GET Request to: $url');
      
      final response = await http.get(
        url,
        headers: await _getHeaders(),
      );

      debugPrint('📥 Response Status: ${response.statusCode}');
      debugPrint('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('📦 Parsed Data: $data');
        
        String? tradeId;
        
        if (data is Map<String, dynamic>) {
          // La estructura real es: { success: true, data: { trade: { trade_id: "..." } } }
          if (data['data'] != null) {
            final innerData = data['data'];
            if (innerData is Map<String, dynamic> && innerData['trade'] != null) {
              final trade = innerData['trade'];
              if (trade is Map<String, dynamic>) {
                tradeId = trade['trade_id'] ?? trade['tradeId'];
              }
            }
          }
          
          // Fallback: intentar otras estructuras
          if (tradeId == null) {
            tradeId = data['tradeId'] ?? data['trade_id'];
          }
        }
        
        debugPrint('🎯 Trade ID extraído: $tradeId');
        return tradeId;
      } else {
        debugPrint('❌ Error status: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Error getting trade ID: $e');
      return null;
    }
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await SessionManager.getToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }
}
