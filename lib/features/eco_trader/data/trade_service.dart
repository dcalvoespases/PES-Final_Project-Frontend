import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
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

  /// Crear una nueva reserva para un trade
  Future<Reservation> createReservation({required String tradeId}) async {
    final token = await SessionManager.getToken();
    if (token == null) {
      throw Exception('No hay token de autenticación');
    }

    final url = Uri.parse('$_baseUrl/reservations/create');
    final headers = {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final body = jsonEncode({'tradeId': tradeId});

    try {
      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final reservation = Reservation.fromJson(Map<String, dynamic>.from(data['data']));
          _logger.i('Reserva creada: ${reservation.reservationId}');
          return reservation;
        } else {
          _logger.w('Respuesta inesperada del backend: ${response.body}');
          throw Exception('Error creando reserva: ${data['message'] ?? 'Unknown error'}');
        }
      } else {
        _logger.e('HTTP ${response.statusCode}: ${response.body}');
        throw Exception('Error en backend: ${response.statusCode}');
      }
    } catch (e, st) {
      _logger.e('Excepción en createReservation: $e\n$st');
      rethrow;
    }
  }


  /// Obtener EcoPoints del usuario actual
  Future<int> getUserEcoPoints() async {
    final token = await SessionManager.getToken();
    if (token == null) {
      throw Exception('No hay token de autenticación');
    }

    final url = Uri.parse('$_baseUrl/users/me');
    final headers = {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    };

    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true && data['data'] != null) {
          final userData = Map<String, dynamic>.from(data['data']);
          final points = userData['points'] ?? 0;
          _logger.i('EcoPoints del usuario: $points');
          return points;
        } else {
          _logger.w('Respuesta inesperada: ${response.body}');
          throw Exception('No se pudo obtener puntos del usuario');
        }
      } else {
        _logger.e('HTTP ${response.statusCode}: ${response.body}');
        throw Exception('Error en backend: ${response.statusCode}');
      }
    } catch (e, st) {
      _logger.e('Excepción en getUserEcoPoints: $e\n$st');
      rethrow;
    }
  }
}
