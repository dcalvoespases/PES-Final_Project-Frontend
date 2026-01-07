import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:peskaos_front/core/network/api_config.dart';
import 'package:peskaos_front/session_manager.dart';
import 'package:peskaos_front/features/eco_trader/domain/entities/reservation.dart';

String _baseUrl() => '${ApiConfig.baseUrl}/api';

Future<Map<String, String>> _getHeaders() async {
  final token = await SessionManager.getToken();
  return {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}

class ReservationsService {
  /// Obtener reservas de una publicación específica (para el propietario)
  /// Endpoint: GET /api/reservations/trade/{publicationId}
  Future<List<Reservation>> getReservationsForTrade(String publicationId) async {
    debugPrint('');
    debugPrint('═══════════════════════════════════════════════════════════');
    debugPrint('🔍 OBTENIENDO RESERVAS DE UN TRADE');
    debugPrint('═══════════════════════════════════════════════════════════');
    debugPrint('📋 Publication ID: $publicationId');

    if (publicationId.isEmpty) {
      debugPrint('❌ ERROR: publicationId está vacío');
      return [];
    }

    final url = Uri.parse('${_baseUrl()}/reservations/trade/$publicationId');
    debugPrint('🌐 URL: $url');

    try {
      final headers = await _getHeaders();
      final response = await http.get(url, headers: headers);

      debugPrint('📥 Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        try {
          final decoded = jsonDecode(response.body);
          debugPrint('📦 Response body parseado correctamente');

          // Extraer la lista de datos según la estructura del backend
          dynamic listData;
          if (decoded is Map<String, dynamic>) {
            listData = decoded['data'] ?? decoded['reservations'] ?? [];
          } else if (decoded is List) {
            listData = decoded;
          } else {
            listData = [];
          }

          if (listData is! List) {
            debugPrint('⚠️ La respuesta no contiene una lista de reservas');
            return [];
          }

          debugPrint('✅ Reservas encontradas: ${listData.length}');

          if (listData.isEmpty) {
            debugPrint('ℹ️ Esta publicación no tiene reservas');
            debugPrint('═══════════════════════════════════════════════════════════');
            return [];
          }

          debugPrint('');
          debugPrint('🔍 Parseando ${listData.length} reservas:');
          
          final reservations = <Reservation>[];

          for (var i = 0; i < listData.length; i++) {
            try {
              final json = listData[i];

              if (json is! Map<String, dynamic>) {
                debugPrint('   ⚠️ [$i] Elemento no es Map, saltando');
                continue;
              }

              debugPrint('');
              debugPrint('   📌 Reserva $i:');
              
              final reservation = Reservation.fromJson(json);
              reservations.add(reservation);
              
            } catch (error, st) {
              debugPrint('   ❌ Error parseando reserva $i: $error');
              debugPrint('      Stack: $st');
            }
          }

          debugPrint('');
          debugPrint('═══════════════════════════════════════════════════════════');
          debugPrint('✅ TOTAL RESERVAS PARSEADAS: ${reservations.length}');
          debugPrint('═══════════════════════════════════════════════════════════');

          return reservations;
          
        } catch (e, st) {
          debugPrint('❌ Error parseando respuesta: $e');
          debugPrint('   Stack: $st');
          debugPrint('   Body: ${response.body}');
          return [];
        }
      } else if (response.statusCode == 403) {
        debugPrint('❌ 403 Forbidden: No eres el propietario de esta publicación');
        return [];
      } else if (response.statusCode == 404) {
        debugPrint('⚠️ 404 Not Found: Publicación no encontrada');
        return [];
      } else if (response.statusCode == 400) {
        debugPrint('❌ 400 Bad Request: La publicación no es un Trade');
        return [];
      } else {
        debugPrint('❌ Error HTTP: ${response.statusCode}');
        debugPrint('   Body: ${response.body}');
        return [];
      }
    } catch (e, st) {
      debugPrint('❌ Excepción: $e');
      debugPrint('   Stack: $st');
      return [];
    }
  }

  /// Obtener todas mis reservas (de mis publicaciones)
  Future<List<Reservation>> getMyTradeReservations() async {
    debugPrint('');
    debugPrint('═══════════════════════════════════════════════════════════');
    debugPrint('🔍 OBTENIENDO TODAS MIS RESERVAS');
    debugPrint('═══════════════════════════════════════════════════════════');

    try {
      // Obtener todas mis publicaciones Trade
      final myPublications = await _getMyTradePublications();
      debugPrint('📦 Mis publicaciones Trade: ${myPublications.length}');

      if (myPublications.isEmpty) {
        debugPrint('⚠️ No tengo publicaciones Trade');
        return [];
      }

      List<Reservation> allReservations = [];

      for (var i = 0; i < myPublications.length; i++) {
        final pub = myPublications[i];
        final publicationId = pub['publication_id'] ?? pub['id'] ?? '';
        final title = pub['title'] ?? 'Sin título';

        if (publicationId.isEmpty) {
          debugPrint('   ⚠️ [$i] Publicación sin ID, saltando');
          continue;
        }

        debugPrint('');
        debugPrint('   [$i] Consultando: "$title"');
        debugPrint('       Publication ID: $publicationId');

        try {
          final reservations = await getReservationsForTrade(publicationId);
          debugPrint('       ✅ Encontradas ${reservations.length} reservas');
          allReservations.addAll(reservations);
        } catch (e) {
          debugPrint('       ⚠️ Error: $e');
        }
      }

      debugPrint('');
      debugPrint('═══════════════════════════════════════════════════════════');
      debugPrint('✅ TOTAL DE RESERVAS: ${allReservations.length}');
      debugPrint('═══════════════════════════════════════════════════════════');

      return allReservations;
    } catch (e, st) {
      debugPrint('❌ Error: $e');
      debugPrint('   Stack: $st');
      return [];
    }
  }

  /// Obtener mis publicaciones Trade
  Future<List<Map<String, dynamic>>> _getMyTradePublications() async {
    try {
      final url = Uri.parse('${_baseUrl()}/publications/trades');
      debugPrint('🌐 GET: $url');

      final response = await http.get(url, headers: await _getHeaders());
      debugPrint('📥 Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        dynamic listData;
        if (decoded is Map<String, dynamic>) {
          listData = decoded['data'] ?? decoded['publications'] ?? [];
        } else if (decoded is List) {
          listData = decoded;
        } else {
          listData = [];
        }

        if (listData is! List) return [];

        // Obtener mi username
        final userProfile = await SessionManager.getUserProfile();
        final myUsername = userProfile['username'] ?? '';

        if (myUsername.isEmpty) {
          debugPrint('❌ No se pudo obtener mi username');
          return [];
        }

        debugPrint('👤 Mi username: $myUsername');

        // Filtrar por author
        final myPubs = <Map<String, dynamic>>[];
        for (var pub in listData) {
          if (pub is! Map<String, dynamic>) continue;

          final author = (pub['author'] ?? '').toString();
          if (author.toLowerCase() == myUsername.toLowerCase()) {
            myPubs.add(pub);
          }
        }

        debugPrint('📊 Total filtradas: ${myPubs.length}');
        return myPubs;
      }

      return [];
    } catch (e, st) {
      debugPrint('❌ Error obteniendo publicaciones: $e');
      debugPrint('   Stack: $st');
      return [];
    }
  }

  Future<void> confirmReservation({required String reservationId}) async {
    debugPrint('');
    debugPrint('═══════════════════════════════════════════════════════════');
    debugPrint('✅ CONFIRMANDO RESERVA: $reservationId');

    final url = Uri.parse('${_baseUrl()}/reservations/$reservationId');

    try {
      final response = await http.patch(
        url,
        headers: await _getHeaders(),
        body: jsonEncode({'confirmed': true}),
      );

      debugPrint('   Status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        debugPrint('   ✅ Reserva confirmada');
      } else {
        debugPrint('   ❌ Error: ${response.statusCode}');
      }
      debugPrint('═══════════════════════════════════════════════════════════');
    } catch (e, st) {
      debugPrint('   ❌ Excepción: $e');
      debugPrint('═══════════════════════════════════════════════════════════');
    }
  }

  Future<void> cancelReservation({required String reservationId}) async {
    debugPrint('');
    debugPrint('═══════════════════════════════════════════════════════════');
    debugPrint('❌ CANCELANDO RESERVA: $reservationId');

    final url = Uri.parse('${_baseUrl()}/reservations/$reservationId/cancel');

    try {
      final response = await http.delete(url, headers: await _getHeaders());

      debugPrint('   Status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        debugPrint('   ✅ Reserva cancelada');
      } else {
        debugPrint('   ❌ Error: ${response.statusCode}');
      }
      debugPrint('═══════════════════════════════════════════════════════════');
    } catch (e, st) {
      debugPrint('   ❌ Excepción: $e');
      debugPrint('═══════════════════════════════════════════════════════════');
    }
  }
}
