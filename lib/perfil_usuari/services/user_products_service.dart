import 'dart:convert';
import 'package:http/http.dart' as http;
import '../entities/user_product.dart';
import '../../session_manager.dart';

class UserProductsService {
  final String baseUrl;

  UserProductsService(this.baseUrl);

  /// Obtiene las publicaciones pendientes de un usuario
  Future<List<UserProduct>> getUserProducts(String userId) async {
    var url = Uri.parse('$baseUrl/api/publications/trades/user/$userId');
    print('DEBUG [UserProductsService]: Fetching products for user $userId from $url');

    var res = await SessionManager.getWithAuth(url.toString());

    print('DEBUG [UserProductsService]: Response status: ${res.statusCode}');
    print('DEBUG [UserProductsService]: Response body: ${res.body}');

    // Si falla con 404/400, o retorna 200 con data vacía, intentar obtener el user_id real
    var jsonBodyCheck = res.statusCode == 200 ? jsonDecode(res.body) : null;
    var dataCheck = jsonBodyCheck != null ? (jsonBodyCheck['data'] ?? []) as List : [];
    
    if (res.statusCode == 404 || res.statusCode == 400 || (res.statusCode == 200 && dataCheck.isEmpty)) {
      print('DEBUG [UserProductsService]: Direct user lookup failed or empty (status: ${res.statusCode}, items: ${dataCheck.length}), trying to find real user_id');
      try {
        final allTradesUrl = Uri.parse('$baseUrl/api/publications/trades');
        final allTradesRes = await SessionManager.getWithAuth(allTradesUrl.toString());
        
        if (allTradesRes.statusCode == 200) {
          final allTradesBody = jsonDecode(allTradesRes.body);
          final List allData = allTradesBody['data'] ?? [];
          
          // Buscar el user_id real para este username
          String? realUserId;
          for (var trade in allData) {
            if (trade['author'] == userId && trade['user_id'] != null) {
              realUserId = trade['user_id'].toString();
              print('DEBUG [UserProductsService]: Found real user_id: $realUserId');
              break;
            }
          }
          
          if (realUserId != null && realUserId != userId) {
            // Reintentar con el user_id real
            url = Uri.parse('$baseUrl/api/publications/trades/user/$realUserId');
            res = await SessionManager.getWithAuth(url.toString());
            print('DEBUG [UserProductsService]: Retrying with real user_id, new status: ${res.statusCode}');
          }
        }
      } catch (e) {
        print('DEBUG [UserProductsService]: Error trying to get real user_id: $e');
      }
    }

    if (res.statusCode != 200) {
      throw Exception('Error al obtener productos del usuario (status ${res.statusCode})');
    }

    final jsonBody = jsonDecode(res.body);

    if (jsonBody["success"] != true) {
      print('DEBUG [UserProductsService]: Success is false, message: ${jsonBody["message"]}');
      throw Exception(jsonBody["message"] ?? 'Error en la respuesta del servidor');
    }

    final List data = jsonBody["data"] ?? [];
    print('DEBUG [UserProductsService]: Found ${data.length} products');

    final products = data.map((item) {
      print('DEBUG [UserProductsService]: Processing product item: $item');
      final state = item["publication_state"] ?? item["state"] ?? "Unknown";
      print('DEBUG [UserProductsService]: Product state: $state');
      
      // Considerar como activo si el estado es "Pending" o está disponible
      final isActive = state == "Pending" || 
                       state == "Active" || 
                       item["available"] == true ||
                       item["trade"]?["available"] == true;
      
      print('DEBUG [UserProductsService]: Product ${item["title"]} - isActive: $isActive');
      
      return UserProduct(
        id: item["publication_id"] ?? '',
        title: item["title"] ?? '',
        description: item["description"],
        imageUrl: _extractImageUrl(item["publication_media"]),
        price: item["trade"]?["points_price"]?.toDouble() ?? 0.0,
        isActive: isActive,
        state: null,
        confirmed: null,
        reservationId: null,
        reservationDate: null,
      );
    }).toList();

    print('DEBUG [UserProductsService]: Returning ${products.length} products');
    return products;
  }

  /// Extrae la URL de imagen de publication_media
  /// Maneja tanto formato de array como de objeto simple
  String? _extractImageUrl(dynamic media) {
    if (media == null) return null;

    // Si es un Map (objeto simple)
    if (media is Map<String, dynamic>) {
      final url = media["media_url"];
      if (url != null) {
        print('DEBUG [UserProductsService]: Extracted image URL from object: $url');
        return url;
      }
    }

    // Si es una List (array)
    if (media is List && media.isNotEmpty) {
      final firstItem = media[0];
      if (firstItem is Map<String, dynamic>) {
        final url = firstItem["media_url"];
        if (url != null) {
          print('DEBUG [UserProductsService]: Extracted image URL from array: $url');
          return url;
        }
      }
    }

    print('DEBUG [UserProductsService]: No valid image URL found in media: $media');
    return null;
  }
}
