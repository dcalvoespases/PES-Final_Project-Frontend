import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../features/authentication/data/datasources/auth_local_data_source.dart';
import '../models/reward_model.dart';

abstract class RewardsRemoteDataSource {
  Future<List<RewardModel>> getRewards();
  Future<RewardModel> getRewardDetail(String rewardId);
}

class RewardsRemoteDataSourceImpl implements RewardsRemoteDataSource {
  final http.Client client;
  final String baseUrl;
  final AuthLocalDataSource authLocalDataSource;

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
      final Map<String, dynamic> data = jsonDecode(response.body);
      if (data['success'] == true) {
        final List<dynamic> rewardsJson = data['data'];
        return rewardsJson.map((json) => RewardModel.fromJson(json)).toList();
      }
      throw Exception(data['message'] ?? 'Error al obtener recompensas');
    } else {
      throw Exception('Error del servidor: ${response.statusCode}');
    }
  }

  @override
  Future<RewardModel> getRewardDetail(String rewardId) async {
    final response = await client.get(
      Uri.parse('$baseUrl/api/publications/rewards/$rewardId'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      if (data['success'] == true) {
        return RewardModel.fromJson(data['data']);
      }
      throw Exception(data['message'] ?? 'Error al obtener detalle de recompensa');
    } else {
      // Fallback a buscar en la lista si el endpoint no existe
      final rewards = await getRewards();
      return rewards.firstWhere((r) => r.id == rewardId);
    }
  }
}
