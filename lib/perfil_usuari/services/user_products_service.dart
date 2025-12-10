import 'dart:convert';
import 'package:http/http.dart' as http;
import '../entities/user_product.dart';

class UserProductsService {
  final String baseUrl;
  UserProductsService(this.baseUrl);

  Future<List<UserProduct>> getUserProducts(String userId) async {
    final url = Uri.parse('$baseUrl/products/user/$userId');

    final res = await http.get(url);

    if (res.statusCode != 200) {
      throw Exception('Error al obtener productos del usuario');
    }

    final jsonBody = jsonDecode(res.body);

    if (jsonBody["success"] != true) {
      throw Exception(jsonBody["message"] ?? 'Error en la respuesta del servidor');
    }

    final List data = jsonBody["data"];

    return data.map((item) {
      return UserProduct(
        id: item["publication_id"],
        title: item["title"],
        imageUrl: item["publication_media"] != null &&
                item["publication_media"].isNotEmpty
            ? item["publication_media"][0]["media_url"]
            : null,
        price: item["trade"]?["points_price"]?.toDouble() ?? 0.0,
        isActive: item["reward"]?["available"] ?? false,
      );
    }).toList();
  }
}
