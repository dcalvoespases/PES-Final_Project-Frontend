import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:peskaos_front/core/network/api_config.dart';
import 'package:peskaos_front/session_manager.dart';
import 'package:peskaos_front/features/eco_trader/domain/entities/reservation.dart';
import 'package:peskaos_front/features/eco_trader/data/posts_service.dart';

String _baseUrl() => '${ApiConfig.baseUrl}/api';

/// Cache temporal de productos ya solicitados (publicationId -> timestamp)
/// Se limpia automáticamente después de 5 minutos
final Map<String, DateTime> _requestedProductsCache = {};

void _cleanExpiredCache() {
  final now = DateTime.now();
  _requestedProductsCache.removeWhere((key, timestamp) {
    return now.difference(timestamp).inMinutes > 5;
  });
}

Future<Map<String, String>> _getHeaders() async {
  final token = await SessionManager.getToken();
  return {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}

class ReservationsService {
  
  /// ✅ NUEVO: Obtener detalles completos de una publicación
  /// Endpoint: GET /api/publications/{publicationId}
  Future<Map<String, dynamic>> _getPublicationDetails(String publicationId) async {
    try {
      final url = Uri.parse('${_baseUrl()}/publications/$publicationId');
      debugPrint('      🌐 GET: $url');

      final response = await http.get(url, headers: await _getHeaders());

      debugPrint('      📥 Status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        
        debugPrint('      📋 Response body completo:');
        debugPrint('      $decoded');
        
        if (decoded is Map<String, dynamic>) {
          final data = decoded['data'] ?? decoded;
          
          debugPrint('      🔍 Data extraída:');
          debugPrint('      $data');
          
          // ✅ Buscar points_price en todas las rutas posibles
          int? pointsPrice;
          
          // Ruta 1: data.trade.points_price
          if (data['trade'] is Map<String, dynamic>) {
            pointsPrice = _parseToInt(data['trade']['points_price']);
            debugPrint('      ✅ Encontrado en trade.points_price: $pointsPrice');
          }
          
          // Ruta 2: data.points_price (nivel superior)
          if (pointsPrice == null) {
            pointsPrice = _parseToInt(data['points_price']);
            if (pointsPrice != null) {
              debugPrint('      ✅ Encontrado en points_price: $pointsPrice');
            }
          }
          
          // Ruta 3: data.ecoPoints
          if (pointsPrice == null) {
            pointsPrice = _parseToInt(data['ecoPoints']);
            if (pointsPrice != null) {
              debugPrint('      ✅ Encontrado en ecoPoints: $pointsPrice');
            }
          }
          
          // Ruta 4: buscar en todas las keys
          if (pointsPrice == null) {
            debugPrint('      🔎 Buscando en todas las keys...');
            data.forEach((key, value) {
              debugPrint('         - $key: $value (tipo: ${value.runtimeType})');
            });
          }
          
          // Retornar con el points_price al nivel superior para facilitar acceso
          return {
            ...data,
            'points_price': pointsPrice,
          };
        }
      } else {
        debugPrint('      ❌ Error HTTP ${response.statusCode}');
        debugPrint('      Body: ${response.body}');
      }

      return {};
    } catch (e, st) {
      debugPrint('      ❌ Exception: $e');
      debugPrint('      Stack: $st');
      return {};
    }
  }

  /// Obtener todas mis reservas (de mis publicaciones) con info del producto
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

      // ✅ Crear mapa de publicationId -> ecoPoints (price)
      // La estructura real es: pub['price'] (es el points_price del trade)
      final Map<String, int> publicationEcoPoints = {};
      for (var pub in myPublications) {
        final pubId = (pub['publication_id'] ?? pub['id'] ?? '').toString();
        if (pubId.isNotEmpty) {
          // ✅ El precio/points_price está en pub['price']
          final ecoPoints = _parseToInt(pub['price']);
          
          if (ecoPoints != null && ecoPoints > 0) {
            publicationEcoPoints[pubId] = ecoPoints;
            debugPrint('   ✅ $pubId → $ecoPoints pts');
          } else {
            debugPrint('   ⚠️ $pubId → Sin price válido');
          }
        }
      }

      List<Reservation> allReservations = [];

      for (var i = 0; i < myPublications.length; i++) {
        final pub = myPublications[i];
        final publicationId = (pub['publication_id'] ?? pub['id'] ?? '').toString();
        final title = (pub['title'] ?? 'Sin título').toString();
        final ecoPoints = publicationEcoPoints[publicationId] ?? 0;

        if (publicationId.isEmpty) {
          debugPrint('   ⚠️ [$i] Publicación sin ID, saltando');
          continue;
        }

        debugPrint('');
        debugPrint('   [$i] Consultando: "$title"');
        debugPrint('       Publication ID: $publicationId');
        debugPrint('       EcoPoints: $ecoPoints pts');

        try {
          var reservations = await getReservationsForTrade(publicationId);
          
          // ✅ Enriquecer reservas con info del producto
          reservations = reservations.map((res) {
            return Reservation(
              reservationId: res.reservationId,
              tradeId: res.tradeId,
              publicationId: res.publicationId ?? publicationId,
              status: res.status,
              createdAt: res.createdAt,
              publicationTitle: title,
              ecoPoints: ecoPoints,
              clientId: res.clientId,
              clientUsername: res.clientUsername,
              clientName: res.clientName,
              clientEmail: res.clientEmail,
              clientProfilePicture: res.clientProfilePicture,
              clientPoints: res.clientPoints,
            );
          }).toList();
          
          debugPrint('       ✅ Encontradas ${reservations.length} reservas');
          debugPrint('       📝 Enriquecidas con: "$title" ($ecoPoints pts)');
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

  /// Helper para parsear a int
  static int? _parseToInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  /// Obtener mis publicaciones Trade con información completa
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

        // Filtrar por author y extraer info completa
        final myPubs = <Map<String, dynamic>>[];
        for (var pub in listData) {
          if (pub is! Map<String, dynamic>) continue;

          final author = (pub['author'] ?? '').toString();
          if (author.toLowerCase() == myUsername.toLowerCase()) {
            final pubId = pub['publication_id'] ?? pub['id'];
            final title = pub['title'];
            final price = pub['price']; // ✅ EcoPoints está en price
            
            debugPrint('   📌 Publicación encontrada:');
            debugPrint('      ID: $pubId');
            debugPrint('      Título: $title');
            debugPrint('      EcoPoints (price): $price');
            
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
              
              // ✅ FILTRAR: Solo mostrar reservas pendientes (confirmed == false)
              // El backend usa el campo 'confirmed' (boolean), no 'status'
              final confirmed = json['confirmed'] ?? false;
              final reservationId = json['reservation_id'] ?? '';
              final tradeTitle = json['trade']?['publication']?['title'] ?? 'sin título';
              
              debugPrint('   🔍 reservation_id: $reservationId');
              debugPrint('   📦 trade title: $tradeTitle');
              debugPrint('   ✅ confirmed: $confirmed (tipo: ${confirmed.runtimeType})');
              
              if (confirmed == true) {
                debugPrint('   ⏭️ Saltando reserva confirmada (confirmed=true)');
                continue;
              }
              
              debugPrint('   ✅ Reserva PENDIENTE - se incluirá en la lista');
              final reservation = Reservation.fromJson(json);
              
              reservations.add(reservation);
              
            } catch (error, st) {
              debugPrint('   ❌ Error parseando reserva $i: $error');
              debugPrint('      Stack: $st');
            }
          }

          debugPrint('');
          debugPrint('═══════════════════════════════════════════════════════════');
          debugPrint('✅ TOTAL RESERVAS PENDIENTES: ${reservations.length}');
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

  Future<void> confirmReservation({
    required String reservationId,
    String? publicationId,
  }) async {
    debugPrint('');
    debugPrint('═══════════════════════════════════════════════════════════');
    debugPrint('✅ CONFIRMANDO RESERVA: $reservationId');
    debugPrint('   Publication ID: $publicationId');

    final url = Uri.parse('${_baseUrl()}/reservations/$reservationId');
    
    debugPrint('🌐 URL: $url');
    debugPrint('📤 Body: {"confirmed": true}');

    try {
      final response = await http.patch(
        url,
        headers: await _getHeaders(),
        body: jsonEncode({'confirmed': true}),
      );

      debugPrint('   📥 Status: ${response.statusCode}');
      debugPrint('   📥 Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        debugPrint('   ✅ Reserva confirmada exitosamente en el backend');
        
        // Parsear la respuesta para verificar
        if (response.body.isNotEmpty && response.statusCode == 200) {
          try {
            final responseData = jsonDecode(response.body);
            debugPrint('   📦 Respuesta parseada: $responseData');
            
            // Verificar si el campo confirmed está actualizado
            if (responseData is Map) {
              final confirmedInResponse = responseData['data']?['confirmed'] ?? 
                                          responseData['confirmed'];
              debugPrint('   🔍 Campo confirmed en respuesta: $confirmedInResponse');
            }
          } catch (e) {
            debugPrint('   ⚠️ No se pudo parsear la respuesta: $e');
          }
        }
        
        // ════════════════════════════════════════════════════════════════
        // ACTUALIZAR ESTADO DEL PRODUCTO A COMPLETED
        // ════════════════════════════════════════════════════════════════
        if (publicationId != null && publicationId.isNotEmpty) {
          debugPrint('');
          debugPrint('─────────────────────────────────────────────────────────────');
          debugPrint('🔄 ACTUALIZANDO ESTADO DEL PRODUCTO A COMPLETED');
          debugPrint('─────────────────────────────────────────────────────────────');
          
          try {
            final postsService = PostsService();
            final success = await postsService.updateTradeStatus(
              tradeId: publicationId,
              status: 'completed',
            );
            
            if (success) {
              debugPrint('   ✅ Estado actualizado a COMPLETED');
            } else {
              debugPrint('   ⚠️ No se pudo actualizar el estado');
            }
          } catch (e) {
            debugPrint('   ❌ Error al actualizar estado: $e');
          }
          
          debugPrint('─────────────────────────────────────────────────────────────');
        } else {
          debugPrint('   ℹ️ No se proporcionó publicationId, omitiendo actualización de estado');
        }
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

  /// ✅ NUEVO: Verificar si el usuario actual ya solicitó un producto
  /// Retorna true si ya existe una solicitud pendiente para este producto
  Future<bool> userAlreadyRequestedProduct(String publicationId) async {
    debugPrint('');
    debugPrint('═══════════════════════════════════════════════════════════');
    debugPrint('🔍 VERIFICANDO SI USUARIO YA SOLICITÓ: $publicationId');
    debugPrint('═══════════════════════════════════════════════════════════');

    try {
      // Limpiar caché expirado
      _cleanExpiredCache();
      
      // Verificar caché local primero (para prevenir duplicados rápidos)
      if (_requestedProductsCache.containsKey(publicationId)) {
        final timestamp = _requestedProductsCache[publicationId]!;
        final minutesAgo = DateTime.now().difference(timestamp).inMinutes;
        debugPrint('   ⚠️ Producto solicitado hace $minutesAgo minutos (caché)');
        debugPrint('   ✅ Ya solicitado: true (desde caché)');
        debugPrint('═══════════════════════════════════════════════════════════');
        return true;
      }
      
      debugPrint('   ℹ️ No encontrado en caché, verificando backend...');
      debugPrint('   ⚠️ NOTA: Sin endpoint específico, esta verificación es limitada');
      
      // Como no existe endpoint para obtener "mis reservas como comprador",
      // solo podemos confiar en la caché local para prevenir duplicados inmediatos
      debugPrint('   ✅ Ya solicitado: false');
      debugPrint('═══════════════════════════════════════════════════════════');
      
      return false;
    } catch (e, st) {
      debugPrint('   ❌ Error: $e');
      debugPrint('   Stack: $st');
      debugPrint('═══════════════════════════════════════════════════════════');
      return false;
    }
  }
  
  /// Marcar un producto como solicitado en la caché
  static void markProductAsRequested(String publicationId) {
    _requestedProductsCache[publicationId] = DateTime.now();
    debugPrint('📝 Producto $publicationId marcado como solicitado en caché');
  }
}
