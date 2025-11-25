import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../authentication/data/datasources/auth_local_data_source.dart';
import '../models/profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileModel> getProfile();
  Future<ProfileModel> updateProfile(Map<String, dynamic> fields);
  Future<void> updateLanguage(String language);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final http.Client client;
  final AuthLocalDataSource authLocalDataSource;
  final String baseUrl;

  ProfileRemoteDataSourceImpl({
    required this.client,
    required this.authLocalDataSource,
    required this.baseUrl,
  });

  Future<Map<String, String>> _getHeaders() async {
    final tokenModel = await authLocalDataSource.getCachedToken();
    if (tokenModel == null) {
      throw AuthenticationException('Token no disponible');
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${tokenModel.token}',
    };
  }

  @override
  Future<ProfileModel> getProfile() async {
    final headers = await _getHeaders();

    final response = await client.get(
      Uri.parse('$baseUrl/users/me'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      return ProfileModel.fromJson(jsonData['data']);
    } else if (response.statusCode == 401) {
      throw AuthenticationException('Sesión no autenticada');
    } else {
      final errorData = json.decode(response.body);
      throw ServerException(
        errorData['message'] ?? 'Error al obtener perfil',
      );
    }
  }

  @override
  Future<ProfileModel> updateProfile(Map<String, dynamic> fields) async {
    final headers = await _getHeaders();

    final response = await client.put(
      Uri.parse('$baseUrl/users/me'),
      headers: headers,
      body: json.encode(fields),
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      return ProfileModel.fromJson(jsonData['data']);
    } else if (response.statusCode == 401) {
      throw AuthenticationException('Sesión no autenticada');
    } else {
      final errorData = json.decode(response.body);
      throw ServerException(
        errorData['message'] ?? 'Error al actualizar perfil',
      );
    }
  }

  @override
  Future<void> updateLanguage(String language) async {
    final headers = await _getHeaders();

    final response = await client.put(
      Uri.parse('$baseUrl/users/language'),
      headers: headers,
      body: json.encode({'newLanguage': language}),
    );

    if (response.statusCode == 200) {
      return;
    } else if (response.statusCode == 401) {
      throw AuthenticationException('Sesión no autenticada');
    } else {
      final errorData = json.decode(response.body);
      throw ServerException(
        errorData['message'] ?? 'Error al actualizar idioma',
      );
    }
  }
}
