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
  final String? clientName;

  Reservation({
    required this.reservationId,
    required this.tradeId,
    required this.clientId,
    required this.reservationDate,
    required this.confirmed,
    this.clientName,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    final client = json['client'] as Map<String, dynamic>?;
    return Reservation(
      reservationId: json['reservation_id'] ?? '',
      tradeId: json['trade_id'] ?? '',
      clientId: json['client_id'] ?? '',
      reservationDate: DateTime.parse(json['reservation_date'] ?? DateTime.now().toIso8601String()),
      confirmed: json['confirmed'] ?? false,
      clientName: client != null ? '${client['name'] ?? ''} ${client['surname'] ?? ''}' : null,
    );
  }
}

class ReservationsService {
  final Logger _logger = Logger();

  String _baseUrl() => '${ApiConfig.baseUrl}/api';

  Future<List<Reservation>> getUserReservations({String? userId}) async {
    final uid = userId ?? await _getCurrentUserId();
    final url = Uri.parse('${_baseUrl()}/reservations/user/$uid');
    final token = await SessionManager.getToken();
    if (token == null) throw Exception('No hay token de autenticación');

    try {
      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      if (response.statusCode != 200) {
        _logger.e('HTTP ${response.statusCode}: ${response.body}');
        throw Exception('Error obteniendo reservas');
      }

      final data = jsonDecode(response.body);
      if (data['success'] != true || data['data'] == null) {
        _logger.w('Respuesta inesperada: ${response.body}');
        throw Exception('No se pudieron obtener las reservas');
      }

      final List<dynamic> reservationsJson = data['data'];
      return reservationsJson
          .map((json) => Reservation.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    } catch (e, st) {
      _logger.e('Excepción en getUserReservations: $e\n$st');
      rethrow;
    }
  }

  Future<void> confirmReservation(String reservationId) async {
    final url = Uri.parse('${_baseUrl()}/reservations/$reservationId');
    final token = await SessionManager.getToken();
    if (token == null) throw Exception('No hay token de autenticación');

    try {
      final response = await http.patch(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'confirmed': true}),
      );

      if (response.statusCode != 200) {
        _logger.e('HTTP ${response.statusCode}: ${response.body}');
        throw Exception('Error confirmando reserva');
      }
    } catch (e, st) {
      _logger.e('Excepción en confirmReservation: $e\n$st');
      rethrow;
    }
  }

  Future<void> cancelReservation(String reservationId) async {
    final url = Uri.parse('${_baseUrl()}/reservations/$reservationId/cancel');
    final token = await SessionManager.getToken();
    if (token == null) throw Exception('No hay token de autenticación');

    try {
      final response = await http.delete(url, headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      if (response.statusCode != 200) {
        _logger.e('HTTP ${response.statusCode}: ${response.body}');
        throw Exception('Error cancelando reserva');
      }
    } catch (e, st) {
      _logger.e('Excepción en cancelReservation: $e\n$st');
      rethrow;
    }
  }

  Future<String> _getCurrentUserId() async {
    final profile = await SessionManager.getUserProfile();
    return profile['uid'] ?? '';
  }
}
