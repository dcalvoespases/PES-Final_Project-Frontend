import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:peskaos_front/core/network/api_config.dart';
import 'package:peskaos_front/session_manager.dart';
import 'package:peskaos_front/features/eco_trader/domain/entities/reservation.dart';

String _baseUrl() => '${ApiConfig.baseUrl}/api';

Future<Map<String, String>> _getHeaders() async {
  final token = await SessionManager.getToken();
  debugPrint('🔐 Token para headers: ${token?.substring(0, 20)}...');
  return {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}

class ReservationsService {
  Future<List<Reservation>> getUserReservations({required String userId}) async {
    debugPrint('');
    debugPrint('═══════════════════════════════════════════════════════════');
    debugPrint('🔍 OBTENIENDO RESERVAS DEL USUARIO');
    debugPrint('═══════════════════════════════════════════════════════════');
    debugPrint('📱 User ID solicitado: $userId');
    debugPrint('📱 Longitud del userId: ${userId.length}');
    debugPrint('📱 userId isEmpty: ${userId.isEmpty}');
    
    if (userId.isEmpty) {
      debugPrint('❌ ERROR: userId está vacío, no se puede consultar');
      throw Exception('userId no puede estar vacío');
    }
    
    final url = Uri.parse('${_baseUrl()}/reservations/user/$userId');
    debugPrint('🌐 URL completa: $url');
    debugPrint('🌐 Base URL: ${_baseUrl()}');
    debugPrint('🌐 ApiConfig.baseUrl: ${ApiConfig.baseUrl}');

    final headers = await _getHeaders();
    debugPrint('📋 Headers enviados:');
    headers.forEach((key, value) {
      if (key == 'Authorization') {
        debugPrint('   $key: ${value.substring(0, 30)}...');
      } else {
        debugPrint('   $key: $value');
      }
    });

    debugPrint('');
    debugPrint('📤 Enviando GET request...');
    
    final response = await http.get(url, headers: headers);
    
    debugPrint('');
    debugPrint('📥 RESPUESTA RECIBIDA:');
    debugPrint('   Status Code: ${response.statusCode}');
    debugPrint('   Status: ${response.statusCode == 200 ? "✅ OK" : "❌ ERROR"}');
    debugPrint('   Body Length: ${response.body.length} caracteres');
    debugPrint('   Body: ${response.body}');

    if (response.statusCode == 200) {
      debugPrint('');
      debugPrint('🔄 Parseando respuesta JSON...');
      
      try {
        final decoded = jsonDecode(response.body);
        debugPrint('✅ JSON parseado exitosamente');
        debugPrint('📦 Estructura del JSON:');
        debugPrint('   Tipo: ${decoded.runtimeType}');
        
        if (decoded is Map<String, dynamic>) {
          debugPrint('   Keys disponibles: ${decoded.keys.toList()}');
          decoded.forEach((key, value) {
            debugPrint('   - $key: ${value.runtimeType} ${value is List ? "(${value.length} items)" : ""}');
          });
        }

        dynamic listData;
        if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('data')) {
            listData = decoded['data'];
            debugPrint('✅ Datos encontrados en decoded["data"]');
          } else if (decoded.containsKey('reservations')) {
            listData = decoded['reservations'];
            debugPrint('✅ Datos encontrados en decoded["reservations"]');
          } else {
            debugPrint('⚠️ No se encontró "data" ni "reservations" en el JSON');
            listData = decoded;
          }
        } else {
          listData = decoded;
        }

        debugPrint('');
        debugPrint('📊 Procesando listData:');
        debugPrint('   Tipo de listData: ${listData.runtimeType}');

        if (listData is List) {
          debugPrint('   ✅ listData es una Lista con ${listData.length} elementos');
          
          if (listData.isEmpty) {
            debugPrint('');
            debugPrint('⚠️⚠️⚠️ LA LISTA ESTÁ VACÍA - NO HAY RESERVAS ⚠️⚠️⚠️');
            debugPrint('');
            debugPrint('🔍 DIAGNÓSTICO:');
            debugPrint('   1. El endpoint respondió correctamente (200 OK)');
            debugPrint('   2. El backend dice que el usuario tiene 0 reservas');
            debugPrint('   3. Posibles causas:');
            debugPrint('      a) El userId no coincide con el propietario del trade');
            debugPrint('      b) Las reservas se crearon con otro userId');
            debugPrint('      c) El backend filtra por client_id en lugar de owner');
            debugPrint('');
            debugPrint('💡 VERIFICACIONES NECESARIAS:');
            debugPrint('   - User ID usado: $userId');
            debugPrint('   - ¿Este ID es del PROPIETARIO (aut1)?');
            debugPrint('   - Propietario esperado: Dm22yDRfXHOEsNCS4hIVXoErEo83 (aut1)');
            debugPrint('   - Solicitante: cCdiZzTyoPe7p7pJHGzoQDGe0zP2 (albareb004)');
            debugPrint('');
            debugPrint('🔧 ACCIÓN REQUERIDA:');
            debugPrint('   Verifica en el backend que el endpoint filtre por:');
            debugPrint('   - El PROPIETARIO del trade (owner_id/client_id del trade)');
            debugPrint('   - NO por el client_id de la reserva (el solicitante)');
            debugPrint('═══════════════════════════════════════════════════════════');
            return [];
          }

          debugPrint('   🔍 Inspeccionando elementos de la lista:');
          for (int i = 0; i < listData.length; i++) {
            final item = listData[i];
            debugPrint('');
            debugPrint('   📋 Elemento [$i]:');
            debugPrint('      Tipo: ${item.runtimeType}');
            if (item is Map<String, dynamic>) {
              debugPrint('      Keys: ${item.keys.toList()}');
              debugPrint('      reservation_id: ${item['reservation_id'] ?? item['reservationId']}');
              debugPrint('      trade_id: ${item['trade_id'] ?? item['tradeId']}');
              debugPrint('      client_id: ${item['client_id'] ?? item['clientId']}');
              debugPrint('      confirmed: ${item['confirmed']}');
            } else {
              debugPrint('      ⚠️ El elemento NO es un Map');
            }
          }

          debugPrint('');
          debugPrint('🏗️ Convirtiendo a objetos Reservation...');
          final reservations = listData
              .whereType<Map<String, dynamic>>()
              .map((e) {
                try {
                  final reservation = Reservation.fromJson(e);
                  debugPrint('   ✅ Reservation creada: ${reservation.reservationId}');
                  return reservation;
                } catch (error) {
                  debugPrint('   ❌ Error creando Reservation: $error');
                  debugPrint('      JSON problemático: $e');
                  rethrow;
                }
              })
              .toList();

          debugPrint('');
          debugPrint('═══════════════════════════════════════════════════════════');
          debugPrint('✅ RESERVAS OBTENIDAS EXITOSAMENTE');
          debugPrint('   Total de reservas: ${reservations.length}');
          debugPrint('═══════════════════════════════════════════════════════════');
          debugPrint('');
          
          return reservations;
        }

        if (listData is Map<String, dynamic>) {
          debugPrint('   ℹ️ listData es un Map (objeto único)');
          try {
            final reservation = Reservation.fromJson(listData);
            debugPrint('   ✅ Reservation única creada: ${reservation.reservationId}');
            debugPrint('═══════════════════════════════════════════════════════════');
            return [reservation];
          } catch (error) {
            debugPrint('   ❌ Error creando Reservation desde Map: $error');
            rethrow;
          }
        }

        debugPrint('   ⚠️ listData no es ni List ni Map');
        debugPrint('   Tipo inesperado: ${listData.runtimeType}');
        debugPrint('═══════════════════════════════════════════════════════════');
        return [];

      } catch (e, stackTrace) {
        debugPrint('');
        debugPrint('❌ ERROR AL PARSEAR JSON:');
        debugPrint('   Error: $e');
        debugPrint('   StackTrace: $stackTrace');
        debugPrint('═══════════════════════════════════════════════════════════');
        rethrow;
      }
    } else {
      debugPrint('');
      debugPrint('❌ ERROR EN LA PETICIÓN HTTP');
      debugPrint('   Status: ${response.statusCode}');
      debugPrint('   Body: ${response.body}');
      debugPrint('═══════════════════════════════════════════════════════════');
      throw Exception('Error al obtener reservas: ${response.statusCode}');
    }
  }

  Future<void> confirmReservation({required String reservationId}) async {
    debugPrint('');
    debugPrint('═══════════════════════════════════════════════════════════');
    debugPrint('✅ CONFIRMANDO RESERVA');
    debugPrint('   Reservation ID: $reservationId');
    
    final url = Uri.parse('${_baseUrl()}/reservations/$reservationId/confirm');
    debugPrint('   URL: $url');

    final response = await http.post(url, headers: await _getHeaders());
    debugPrint('   Status: ${response.statusCode}');
    debugPrint('   Body: ${response.body}');
    debugPrint('═══════════════════════════════════════════════════════════');

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error confirmando reserva: ${response.statusCode}');
    }
  }

  Future<void> cancelReservation({required String reservationId}) async {
    debugPrint('');
    debugPrint('═══════════════════════════════════════════════════════════');
    debugPrint('❌ CANCELANDO RESERVA');
    debugPrint('   Reservation ID: $reservationId');
    
    final url = Uri.parse('${_baseUrl()}/reservations/$reservationId/cancel');
    debugPrint('   URL: $url');

    final response = await http.post(url, headers: await _getHeaders());
    debugPrint('   Status: ${response.statusCode}');
    debugPrint('   Body: ${response.body}');
    debugPrint('═══════════════════════════════════════════════════════════');

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error cancelando reserva: ${response.statusCode}');
    }
  }
}
