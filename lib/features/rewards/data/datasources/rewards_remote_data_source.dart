import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../features/authentication/data/datasources/auth_local_data_source.dart';
import '../models/reward_model.dart';

abstract class RewardsRemoteDataSource {
  Future<List<RewardModel>> getRewards();
  Future<RewardModel> getRewardDetail(String rewardId);
  Future<RewardModel> updateRewardAvailability(
    String rewardId,
    bool available,
  );
  Future<void> buyReward(String rewardId);
  Future<List<RewardModel>> getBoughtRewards(String userId);
}

class RewardsRemoteDataSourceImpl implements RewardsRemoteDataSource {
  final http.Client client;
  final String baseUrl;
  final AuthLocalDataSource authLocalDataSource;

  List<dynamic> _extractList(dynamic payload) {
    if (payload is List) return payload;
    if (payload is! Map) return [];
    
    // Lista de keys comunes donde el backend podría envolver la lista
    final keys = ['data', 'docs', 'purchases', 'rewards', 'items', 'results', 'publications'];
    for (var key in keys) {
      if (payload[key] is List) return payload[key];
    }
    
    // Si no encontramos ninguna key pero el objeto en sí tiene valores que son listas
    // (Caso raro donde la key es dinámica)
    for (var value in payload.values) {
      if (value is List) return value;
    }
    
    return [];
  }

  Map<String, dynamic>? _extractObject(dynamic payload) {
    if (payload is Map && payload['data'] is Map) {
      return Map<String, dynamic>.from(payload['data'] as Map);
    }
    if (payload is Map) return Map<String, dynamic>.from(payload);
    return null;
  }

  RewardsRemoteDataSourceImpl({
    required this.client,
    required this.baseUrl,
    required this.authLocalDataSource,
  });

  Future<Map<String, String>> _getHeaders() async {
    final headers = {'Content-Type': 'application/json'};
    final tokenModel = await authLocalDataSource.getCachedToken();
    if (tokenModel != null) {
      headers['Authorization'] = 'Bearer ${tokenModel.token}';
    }
    return headers;
  }

  @override
  Future<List<RewardModel>> getRewards() async {
    final response = await client.get(
      Uri.parse('$baseUrl/api/publications/rewards'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final dynamic payload = jsonDecode(response.body);
      final dynamic data = (payload is Map && payload.containsKey('data'))
          ? payload['data']
          : payload;

      final rewardsJson = _extractList(data);
      return rewardsJson
          .whereType<Map<String, dynamic>>()
          .map(RewardModel.fromJson)
          .toList();
    } else {
      throw Exception(
        'Error del servidor (${response.statusCode}): ${response.body}',
      );
    }
  }

  @override
  Future<RewardModel> getRewardDetail(String rewardId) async {
    final response = await client.get(
      Uri.parse('$baseUrl/api/publications/rewards/$rewardId'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final dynamic payload = jsonDecode(response.body);
      final dynamic data = (payload is Map && payload.containsKey('data'))
          ? payload['data']
          : payload;

      final object = _extractObject(data);
      if (object != null) {
        return RewardModel.fromJson(object);
      }
      // Fallback a buscar en la lista si no viene objeto
      final rewards = _extractList(
        data,
      ).whereType<Map<String, dynamic>>().map(RewardModel.fromJson).toList();
      return rewards.firstWhere((r) => r.id == rewardId);
    } else {
      // Fallback a buscar en la lista si el endpoint no existe
      final rewards = await getRewards();
      return rewards.firstWhere((r) => r.id == rewardId);
    }
  }

  @override
  Future<RewardModel> updateRewardAvailability(
    String rewardId,
    bool available,
  ) async {
    final response = await client.patch(
      Uri.parse('$baseUrl/api/publications/rewards/$rewardId/availability'),
      headers: await _getHeaders(),
      body: jsonEncode({'available': available}),
    );

    if (response.statusCode == 200) {
      final dynamic payload = jsonDecode(response.body);
      final dynamic data = (payload is Map && payload.containsKey('data'))
          ? payload['data']
          : payload;

      final object = _extractObject(data);
      if (object != null) {
        return RewardModel.fromJson(object);
      }
      throw Exception('Respuesta inválida del servidor');
    } else if (response.statusCode == 403) {
      throw Exception(
        'No tiene permisos para actualizar este reward. Solo el creador puede hacerlo.',
      );
    } else if (response.statusCode == 404) {
      throw Exception('Reward no encontrado');
    } else {
      throw Exception(
        'Error al actualizar disponibilidad (${response.statusCode}): ${response.body}',
      );
    }
  }

  @override
  Future<void> buyReward(String rewardId) async {
    final response = await client.post(
      Uri.parse('$baseUrl/api/publications/rewards/$rewardId/buy'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      try {
        final errorData = jsonDecode(response.body);
        throw Exception(
          errorData['message'] ??
          errorData['error'] ??
          'Error al canjear la recompensa',
        );
      } catch (e) {
        if (e is Exception) rethrow;
        throw Exception('Error del servidor (${response.statusCode})');
      }
    }
  }

  @override
  Future<List<RewardModel>> getBoughtRewards(String userId) async {
    final response = await client.get(
      Uri.parse('$baseUrl/api/publications/rewards/user/$userId/bought'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final dynamic payload = jsonDecode(response.body);
      
      // Impresión formateada para diagnóstico profundo
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('🔍 DEBUG: API RESPONSE (Bought Rewards)');
      print('📦 Body: ${response.body}');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      
      final dynamic data = (payload is Map && payload.containsKey('data'))
          ? payload['data']
          : payload;

      final boughtJson = _extractList(data);
      print('🔍 DEBUG: Recibidos ${boughtJson.length} elementos de compra.');
      
      return boughtJson.map((item) {
        return RewardModel.fromJson(item as Map<String, dynamic>);
      }).toList();
    } else {
      throw Exception('Error al obtener recompensas canjeadas');
    }
  }
}
