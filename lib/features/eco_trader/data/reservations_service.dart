import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

import '../../../../session_manager.dart';
import '../../../../core/network/api_config.dart';
import 'package:peskaos_front/features/eco_trader/domain/entities/reservation.dart';

class ReservationsService {
  final Logger _logger = Logger();

  String _baseUrl() {
    return '${ApiConfig.baseUrl}/api';
  }

  /// Obtener las reservas del usuario actual
  Future<List<Reservation>> getUserReservations({
    required String userId,
  }) async {
    final token = await SessionManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('No hay token de autenticación');
    }

    final url = Uri.parse('$_baseUrl/reservations/user/$userId');
    final headers = {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    };

    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode != 200) {
        _logger.e(
          'Error HTTP ${response.statusCode} al obtener reservas: ${response.body}',
        );
        throw Exception('Error cargando reservas');
      }

      final decoded = jsonDecode(response.body);
      if (decoded['success'] != true || decoded['data'] == null) {
        _logger.w('Respuesta inesperada del backend: ${response.body}');
        return [];
      }

      final List<dynamic> list = decoded['data'];
      return list
          .map(
            (e) => Reservation.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList();
    } catch (e, st) {
      _logger.e('Excepción en getUserReservations: $e\n$st');
      rethrow;
    }
  }

  /// Confirmar una reserva y transferir EcoPoints
  Future<void> confirmReservation({
    required String reservationId,
  }) async {
    final token = await SessionManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('No hay token de autenticación');
    }

    final url = Uri.parse('$_baseUrl/reservations/$reservationId');
    final headers = {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    try {
      final response = await http.patch(
        url,
        headers: headers,
        body: jsonEncode({'confirmed': true}),
      );

      if (response.statusCode != 200) {
        _logger.e(
          'Error HTTP ${response.statusCode} confirmando reserva: ${response.body}',
        );
        throw Exception('Error confirmando la reserva');
      }

      _logger.i('Reserva $reservationId confirmada correctamente');
    } catch (e, st) {
      _logger.e('Excepción en confirmReservation: $e\n$st');
      rethrow;
    }
  }

  /// Cancelar una reserva
  Future<void> cancelReservation({
    required String reservationId,
  }) async {
    final token = await SessionManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('No hay token de autenticación');
    }

    final url =
        Uri.parse('$_baseUrl/reservations/$reservationId/cancel');
    final headers = {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    };

    try {
      final response = await http.delete(url, headers: headers);

      if (response.statusCode != 200) {
        _logger.e(
          'Error HTTP ${response.statusCode} cancelando reserva: ${response.body}',
        );
        throw Exception('Error cancelando la reserva');
      }

      _logger.i('Reserva $reservationId cancelada correctamente');
    } catch (e, st) {
      _logger.e('Excepción en cancelReservation: $e\n$st');
      rethrow;
    }
  }
}
