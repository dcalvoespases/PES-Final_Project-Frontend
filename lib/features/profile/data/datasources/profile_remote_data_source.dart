import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/logger.dart';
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
      logger.e('❌ Token no disponible');
      throw AuthenticationException('Token no disponible');
    }

    logger.d('✅ Token obtenido: ${tokenModel.token.substring(0, 30)}...');

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${tokenModel.token}',
    };
  }

  @override
  Future<ProfileModel> getProfile() async {
    try {
      print('🔵 Obteniendo perfil...');
      
      final headers = await _getHeaders();
      final url = '$baseUrl/api/users/me';
      
      print('   URL: $url');

      final response = await client
          .get(
            Uri.parse(url),
            headers: headers,
          )
          .timeout(const Duration(seconds: 10));

      print('   Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ Perfil obtenido correctamente');
        final jsonData = json.decode(response.body);
        return ProfileModel.fromJson(jsonData['data']);
      } else if (response.statusCode == 401) {
        print('❌ No autorizado (401)');
        throw AuthenticationException('Sesión no autenticada');
      } else {
        print('❌ Error ${response.statusCode}: ${response.body}');
        final errorData = json.decode(response.body);
        throw ServerException(
          errorData['message'] ?? 'Error al obtener perfil',
        );
      }
    } on http.ClientException catch (e) {
      print('❌ Error de conexión: $e');
      throw NetworkException('Error de conexión: ${e.message}');
    } on SocketException catch (e) {
      print('❌ Error de socket: $e');
      throw NetworkException('No hay conexión: ${e.message}');
    } catch (e) {
      print('❌ Error inesperado: $e');
      if (e is AuthenticationException || e is ServerException) {
        rethrow;
      }
      throw NetworkException('Error: $e');
    }
  }

  @override
  Future<ProfileModel> updateProfile(Map<String, dynamic> fields) async {
    try {
      print('🔵 Actualizando perfil...');
      
      final headers = await _getHeaders();
      final url = '$baseUrl/api/users/me';

      final response = await client
          .put(
            Uri.parse(url),
            headers: headers,
            body: json.encode(fields),
          )
          .timeout(const Duration(seconds: 10));

      print('   Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ Perfil actualizado correctamente');
        final jsonData = json.decode(response.body);
        return ProfileModel.fromJson(jsonData['data']);
      } else if (response.statusCode == 401) {
        throw AuthenticationException('Sesión no autenticada');
      } else {
        print('❌ Error ${response.statusCode}: ${response.body}');
        final errorData = json.decode(response.body);
        throw ServerException(
          errorData['message'] ?? 'Error al actualizar perfil',
        );
      }
    } catch (e) {
      print('❌ Error actualizando perfil: $e');
      if (e is AuthenticationException || e is ServerException) {
        rethrow;
      }
      throw NetworkException('Error: $e');
    }
  }

  @override
  Future<void> updateLanguage(String language) async {
    try {
      print('🔵 Actualizando idioma a: $language');
      
      final headers = await _getHeaders();
      final url = '$baseUrl/api/users/language';

      final response = await client
          .put(
            Uri.parse(url),
            headers: headers,
            body: json.encode({'newLanguage': language}),
          )
          .timeout(const Duration(seconds: 10));

      print('   Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ Idioma actualizado correctamente');
        return;
      } else if (response.statusCode == 401) {
        throw AuthenticationException('Sesión no autenticada');
      } else {
        print('❌ Error ${response.statusCode}: ${response.body}');
        final errorData = json.decode(response.body);
        throw ServerException(
          errorData['message'] ?? 'Error al actualizar idioma',
        );
      }
    } catch (e) {
      print('❌ Error actualizando idioma: $e');
      if (e is AuthenticationException || e is ServerException) {
        rethrow;
      }
      throw NetworkException('Error: $e');
    }
  }
}
