import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/valoration_model.dart';

class ValorationRemoteDataSource {
  final http.Client client;
  final String baseUrl;

  ValorationRemoteDataSource({required this.client, required this.baseUrl});

  Future<List<ValorationModel>> getByReservation(String reservationId) async {
    final url = Uri.parse('$baseUrl/api/reservations/ended/$reservationId/valorations');
    final resp = await client.get(url);
    if (resp.statusCode == 200) {
      final body = json.decode(resp.body) as Map<String, dynamic>;
      final data = body['data'] as List<dynamic>? ?? [];
      return data.map((e) => ValorationModel.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Error fetching valorations: ${resp.statusCode}');
  }

  Future<ValorationModel> create(String reservationId, double score, String comment, String backendJwt) async {
    final url = Uri.parse('$baseUrl/api/reservations/ended/$reservationId/valorations');
    final resp = await client.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $backendJwt',
      },
      body: json.encode({'score': score, 'comment': comment}),
    );
    if (resp.statusCode == 201) {
      final body = json.decode(resp.body) as Map<String, dynamic>;
      final data = body['data'] as Map<String, dynamic>;
      return ValorationModel.fromJson(data);
    }
    throw http.ClientException('Failed to create valoration', url);
  }

  Future<List<ValorationModel>> getReceived(String userId) async {
    final url = Uri.parse('$baseUrl/api/users/$userId/valorations/received');
    final resp = await client.get(url);
    if (resp.statusCode == 200) {
      final body = json.decode(resp.body) as Map<String, dynamic>;
      final data = body['data'] as List<dynamic>? ?? [];
      return data.map((e) => ValorationModel.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Error fetching received valorations: ${resp.statusCode}');
  }

  Future<double> getScore(String userId) async {
    final url = Uri.parse('$baseUrl/api/users/$userId/score');
    final resp = await client.get(url);
    if (resp.statusCode == 200) {
      final body = json.decode(resp.body) as Map<String, dynamic>;
      final score = body['data']?['score'];
      if (score is num) return score.toDouble();
    }
    throw Exception('Error fetching score: ${resp.statusCode}');
  }
}
