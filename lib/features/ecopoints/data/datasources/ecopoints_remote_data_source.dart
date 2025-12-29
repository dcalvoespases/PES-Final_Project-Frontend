import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/logger.dart';
import '../../../authentication/data/datasources/auth_local_data_source.dart';
import '../models/ecopoint_transaction_model.dart';

abstract class EcoPointsRemoteDataSource {
  Future<List<EcoPointTransactionModel>> getTransactionHistory();
  Future<int> getCurrentPoints();
}

class EcoPointsRemoteDataSourceImpl implements EcoPointsRemoteDataSource {
  final AuthLocalDataSource authLocalDataSource;
  final http.Client client;
  final String baseUrl;

  EcoPointsRemoteDataSourceImpl({
    required this.authLocalDataSource,
    required this.client,
    required this.baseUrl,
  });

  @override
  Future<List<EcoPointTransactionModel>> getTransactionHistory() async {
    try {
      final tokenModel = await authLocalDataSource.getCachedToken();
      if (tokenModel == null) {
        throw AuthenticationException('Token no disponible');
      }

      final response = await client.get(
        Uri.parse('$baseUrl/api/gamification/me'),
        headers: {
          'Authorization': 'Bearer ${tokenModel.token}',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final history = jsonData['data']['history'] as List<dynamic>?;
        
        if (history == null) {
          return [];
        }

        return history
            .map((item) => EcoPointTransactionModel.fromJson(item))
            .toList();
      } else if (response.statusCode == 401) {
        throw AuthenticationException('Token inválido o expirado');
      } else {
        throw ServerException();
      }
    } catch (e) {
      if (e is AuthenticationException) rethrow;
      throw ServerException();
    }
  }

  @override
  Future<int> getCurrentPoints() async {
    try {
      final tokenModel = await authLocalDataSource.getCachedToken();
      if (tokenModel == null) {
        throw AuthenticationException('Token no disponible');
      }

      final response = await client.get(
        Uri.parse('$baseUrl/api/gamification/me'),
        headers: {
          'Authorization': 'Bearer ${tokenModel.token}',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final balance = jsonData['data']['balance'];
        
        return balance is int ? balance : int.tryParse(balance.toString()) ?? 0;
      } else if (response.statusCode == 401) {
        throw AuthenticationException('Token inválido o expirado');
      } else {
        throw ServerException();
      }
    } catch (e) {
      if (e is AuthenticationException) rethrow;
      throw ServerException();
    }
  }
}
