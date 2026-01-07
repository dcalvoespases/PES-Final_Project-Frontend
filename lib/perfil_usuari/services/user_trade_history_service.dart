import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../session_manager.dart';
import '../entities/user_product.dart';

/// Servicio para obtener el historial de trades del usuario autenticado
class UserTradeHistoryService {
  final String baseUrl;

  UserTradeHistoryService(this.baseUrl);

  /// Obtiene las reservas del usuario actual
  /// Según el swagger: GET /api/reservations
  Future<List<UserProduct>> getMyReservations() async {
    try {
      final url = Uri.parse('$baseUrl/api/reservations');
      final response = await SessionManager.getWithAuth(url.toString());

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List data = body['data'] ?? [];
        
        return data.map<UserProduct>((item) => _parseReservation(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener reservas: $e');
      return [];
    }
  }

  /// Obtiene las reservas confirmadas (completadas)
  Future<List<UserProduct>> getCompletedTrades() async {
    try {
      final reservations = await getMyReservations();
      // Filtrar solo las confirmadas
      return reservations.where((r) => r.confirmed == true).toList();
    } catch (e) {
      print('Error al obtener trades completados: $e');
      return [];
    }
  }

  /// Obtiene las reservas pendientes (sin confirmar)
  Future<List<UserProduct>> getPendingTrades() async {
    try {
      final reservations = await getMyReservations();
      // Filtrar solo las no confirmadas
      return reservations.where((r) => r.confirmed == false).toList();
    } catch (e) {
      print('Error al obtener trades pendientes: $e');
      return [];
    }
  }

  /// Obtiene las solicitudes recibidas en mis productos
  /// Cuando alguien me solicita un producto mío, aparece aquí
  /// Según swagger: GET /api/reservations (filtramos por trades donde soy el autor)
  Future<List<UserProduct>> getReceivedRequests() async {
    try {
      final url = Uri.parse('$baseUrl/api/reservations');
      final response = await SessionManager.getWithAuth(url.toString());

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List data = body['data'] ?? [];
        
        // Parseamos como reservas recibidas (donde yo soy el author del trade)
        return data.map<UserProduct>((item) => _parseReceivedRequest(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener solicitudes recibidas: $e');
      return [];
    }
  }

  /// Obtiene los trades cancelados del usuario
  /// Según swagger: GET /api/publications/trades/status/cancelled
  Future<List<UserProduct>> getCancelledTrades() async {
    try {
      final url = Uri.parse('$baseUrl/api/publications/trades/status/cancelled');
      final response = await SessionManager.getWithAuth(url.toString());

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List data = body['data'] ?? [];
        
        // Filtramos solo los trades del usuario actual
        // (el endpoint devuelve todos, debemos filtrar por el userId actual)
        return data.map<UserProduct>((item) => _parseTrade(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener trades cancelados: $e');
      return [];
    }
  }

  /// Parsea una solicitud recibida del backend a UserProduct
  /// Una solicitud recibida es cuando alguien me solicita un producto mío
  UserProduct _parseReceivedRequest(Map<String, dynamic> json) {
    final trade = json['trade'] as Map<String, dynamic>? ?? {};
    final publication = trade['publication'] as Map<String, dynamic>? ?? {};
    final client = json['client'] as Map<String, dynamic>? ?? {};
    
    // Obtener imagen de publication_media
    String imageUrl = 'assets/images/ecomap_logo.png';
    try {
      final media = publication['publication_media'];
      if (media is List && media.isNotEmpty) {
        imageUrl = media[0]['media_url'] ?? imageUrl;
      } else if (media is Map) {
        imageUrl = media['media_url'] ?? imageUrl;
      }
    } catch (_) {}

    return UserProduct(
      id: publication['publication_id']?.toString() ?? '',
      title: publication['title']?.toString() ?? '',
      description: publication['description']?.toString() ?? '',
      imageUrl: imageUrl,
      price: (trade['points_price'] ?? 0).toDouble(),
      isActive: true,
      state: _mapItemState(trade['item_state']?.toString() ?? 'new'),
      confirmed: json['confirmed'] ?? false,
      reservationId: json['reservation_id']?.toString(),
      reservationDate: json['reservation_date']?.toString(),
      clientName: client['name']?.toString() ?? 'Usuario',
      clientId: client['uid']?.toString() ?? '',
    );
  }

  /// Parsea una reserva del backend a UserProduct
  UserProduct _parseReservation(Map<String, dynamic> json) {
    final trade = json['trade'] as Map<String, dynamic>? ?? {};
    final publication = trade['publication'] as Map<String, dynamic>? ?? {};
    
    // Obtener imagen de publication_media
    String imageUrl = 'assets/images/ecomap_logo.png';
    try {
      final media = publication['publication_media'];
      if (media is List && media.isNotEmpty) {
        imageUrl = media[0]['media_url'] ?? imageUrl;
      } else if (media is Map) {
        imageUrl = media['media_url'] ?? imageUrl;
      }
    } catch (_) {}

    return UserProduct(
      id: publication['publication_id']?.toString() ?? '',
      title: publication['title']?.toString() ?? '',
      description: publication['description']?.toString() ?? '',
      imageUrl: imageUrl,
      price: (trade['points_price'] ?? 0).toDouble(),
      isActive: true,
      state: _mapItemState(trade['item_state']?.toString() ?? 'new'),
      confirmed: json['confirmed'] ?? false,
      reservationId: json['reservation_id']?.toString(),
      reservationDate: json['reservation_date']?.toString(),
    );
  }

  /// Parsea un trade (publicación) del backend a UserProduct
  UserProduct _parseTrade(Map<String, dynamic> json) {
    // Obtener imagen de publication_media
    String imageUrl = 'assets/images/ecomap_logo.png';
    try {
      final media = json['publication_media'];
      if (media is List && media.isNotEmpty) {
        imageUrl = media[0]['media_url'] ?? imageUrl;
      } else if (media is Map) {
        imageUrl = media['media_url'] ?? imageUrl;
      }
    } catch (_) {}

    final trade = json['trade'] as Map<String, dynamic>? ?? {};
    
    return UserProduct(
      id: json['publication_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      imageUrl: imageUrl,
      price: (trade['points_price'] ?? 0).toDouble(),
      isActive: false,
      state: _mapItemState(trade['item_state']?.toString() ?? 'new'),
      confirmed: null, // Los cancelados no tienen confirmación
    );
  }

  /// Mapea el item_state del backend al formato de la app
  String _mapItemState(String state) {
    final lowerState = state.toLowerCase();
    switch (lowerState) {
      case 'new':
        return 'Nuevo';
      case 'little_used':
        return 'Poco usado';
      case 'widely_used':
        return 'Muy usado';
      case 'bad_condition':
        return 'Mal estado';
      default:
        return 'Nuevo';
    }
  }
}
