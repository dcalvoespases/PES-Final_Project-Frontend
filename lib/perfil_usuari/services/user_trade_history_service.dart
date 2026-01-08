import 'package:flutter/foundation.dart';
import 'package:peskaos_front/features/eco_trader/data/posts_service.dart';
import 'package:peskaos_front/features/eco_trader/domain/entities/product.dart';
import '../entities/user_product.dart';

/// Servicio para obtener el historial de trades del usuario autenticado
/// IMPORTANTE: Este servicio obtiene las RESERVAS que el usuario ha hecho,
/// no los trades que ha publicado.
class UserTradeHistoryService {
  final String baseUrl;
  final PostsService _postsService = PostsService();

  UserTradeHistoryService(this.baseUrl);

  /// Obtiene los trades COMPLETADOS del usuario actual
  /// Son las RESERVAS que el usuario hizo y fueron ACEPTADAS (confirmed: true)
  /// Endpoint: GET /api/reservations (filtrado por confirmed=true)
  Future<List<UserProduct>> getCompletedTrades() async {
    debugPrint(
      '\n═══════════════════════════════════════════════════════════\n'
      '🟢 UserTradeHistoryService.getCompletedTrades\n'
      '═══════════════════════════════════════════════════════════',
    );
    
    try {
      final products = await _postsService.fetchUserReservationsByStatus(isConfirmed: true);
      debugPrint(
        '✅ Reservas confirmadas obtenidas: ${products.length}',
      );
      return products.map((p) => _mapProductToUserProduct(p, 'completed')).toList();
    } catch (e) {
      debugPrint('❌ Error al obtener trades completados: $e');
      return [];
    }
  }

  /// Obtiene los trades PENDIENTES del usuario actual
  /// Son las RESERVAS que el usuario hizo pero AÚN NO FUERON CONFIRMADAS (confirmed: false)
  /// Endpoint: GET /api/reservations (filtrado por confirmed=false)
  Future<List<UserProduct>> getPendingTrades() async {
    debugPrint(
      '\n═══════════════════════════════════════════════════════════\n'
      '🟡 UserTradeHistoryService.getPendingTrades\n'
      '═══════════════════════════════════════════════════════════',
    );
    
    try {
      debugPrint('1️⃣  Llamando a fetchUserReservationsByStatus(isConfirmed: false)...');
      final products = await _postsService.fetchUserReservationsByStatus(isConfirmed: false);
      debugPrint('2️⃣  Respuesta de PostsService: ${products.length} productos');
      
      for (int i = 0; i < products.length; i++) {
        debugPrint('   [$i] ${products[i].title} (status: ${products[i].status})');
      }
      
      final result = products.map((p) => _mapProductToUserProduct(p, 'pending')).toList();
      debugPrint('3️⃣  Mapeados a UserProduct: ${result.length} items');
      
      return result;
    } catch (e) {
      debugPrint('❌ Error al obtener trades pendientes: $e');
      return [];
    }
  }

  /// Obtiene los trades CANCELADOS del usuario actual
  /// Son las RESERVAS que el usuario hizo pero fueron RECHAZADAS
  /// Endpoint: GET /api/reservations (filtrado por cancelled/rejected)
  Future<List<UserProduct>> getCancelledTrades() async {
    debugPrint(
      '\n═══════════════════════════════════════════════════════════\n'
      '🔴 UserTradeHistoryService.getCancelledTrades\n'
      '═══════════════════════════════════════════════════════════',
    );
    
    try {
      final products = await _postsService.fetchUserCancelledReservations();
      debugPrint(
        '✅ Reservas canceladas obtenidas: ${products.length}',
      );
      return products.map((p) => _mapProductToUserProduct(p, 'cancelled')).toList();
    } catch (e) {
      debugPrint('❌ Error al obtener trades cancelados: $e');
      return [];
    }
  }
  
  /// Mapea un Product a UserProduct para mostrar en el historial
  UserProduct _mapProductToUserProduct(Product product, String status) {
    debugPrint(
      '   📦 Mapeando producto: ${product.title} '
      '(ID: ${product.id}, Estado: $status)',
    );

    return UserProduct(
      id: product.id,
      title: product.title,
      description: product.description,
      imageUrl: product.imageUrl,
      price: (product.price ?? 0).toDouble(),
      isActive: status == 'completed',
      state: _mapItemState(product.itemState),
      confirmed: status == 'completed' ? true : (status == 'pending' ? false : null),
      reservationId: product.tradeId,
      reservationDate: null, // Puede ser null, el endpoint no lo proporciona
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
