import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../features/rewards/domain/entities/reward.dart';
import '../../session_manager.dart';

class InstitutionRewardsService {
  final String baseUrl;

  InstitutionRewardsService(this.baseUrl);

  /// Obtiene todos los rewards publicados por una institución
  Future<List<Reward>> getInstitutionRewards(String institutionId) async {
    final url = Uri.parse('$baseUrl/api/publications/rewards/institution/$institutionId');

    final res = await SessionManager.getWithAuth(url.toString());

    if (res.statusCode != 200) {
      throw Exception('Error al obtener rewards de la institución (status ${res.statusCode})');
    }

    final jsonBody = jsonDecode(res.body);

    if (jsonBody["success"] != true) {
      throw Exception(jsonBody["message"] ?? 'Error en la respuesta del servidor');
    }

    final List data = jsonBody["data"] ?? [];

    return data.map((item) {
      return Reward(
        id: item["publication_id"] ?? '',
        name: item["title"] ?? '',
        description: item["description"] ?? '',
        content: item["reward"]?["content"] ?? '',
        ecoPoints: item["reward"]?["points_price"]?.toInt() ?? 0,
        available: item["reward"]?["available"] ?? true,
        imageUrls: item["publication_media"] != null && item["publication_media"].isNotEmpty
            ? List<String>.from(
                item["publication_media"].map((m) => m["media_url"] as String),
              )
            : [],
        category: null,
        rating: null,
        institutionName: item["institution"]?["registered_user"]?["name"] ?? 'Institución',
        institutionId: item["institution"]?["user_id"] ?? institutionId,
        state: item["publication_state"] ?? 'Pending',
        publishedAt: item["date"] != null ? DateTime.tryParse(item["date"]) : null,
      );
    }).toList();
  }
}
