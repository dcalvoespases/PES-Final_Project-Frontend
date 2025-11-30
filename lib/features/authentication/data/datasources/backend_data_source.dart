import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';
import 'package:jwt_decode/jwt_decode.dart';

abstract class BackendDataSource {
  /// Sincroniza el usuario con el backend usando el token de Firebase
  /// Devuelve: { "user": {...}, "token": "jwt_token" }
  Future<Map<String, dynamic>> syncUser(
    String firebaseToken, {
    Map<String, dynamic>? userData,
  });

  /// Obtiene el perfil del usuario desde el backend
  Future<UserModel> getUserProfile(String jwtToken);

  /// Cierra sesión en el backend
  Future<void> logoutUser(String jwtToken);

  /// Borrar cuenta en el backend
  Future<void> deleteUser(String jwtToken);
}

class BackendDataSourceImpl implements BackendDataSource {
  final http.Client client;
  final String? apiIP = dotenv.env['apiIP'];
  final String? apiIPPort = dotenv.env['apiIPPort'];

  BackendDataSourceImpl({required this.client});

  String get _baseUrl => 'http://$apiIP:$apiIPPort/api/users';
  @override
  Future<Map<String, dynamic>> syncUser(
    String firebaseToken, {
    Map<String, dynamic>? userData,
  }) async {
    try {
      print('🔵 DEBUG BackendDataSource - Iniciando sync con backend');
      print('🔵 URL: $_baseUrl/sync');
      print('🔵 Firebase Token: ${firebaseToken.substring(0, 20)}...');
      print('🔵 User Data: ${userData ?? {}}');

      final response = await client.post(
        Uri.parse('$_baseUrl/sync'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $firebaseToken',
        },
        body: jsonEncode(userData ?? {}),
      );

      print('🔵 Response Status: ${response.statusCode}');
      print('🔵 Response Body: ${response.body}');

      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (data['success'] == true && data['jwt'] != null) {
          final String jwt = data['jwt'] as String;

          // ✅ Decodificar el JWT para obtener los datos del usuario
          final Map<String, dynamic> payload = Jwt.parseJwt(jwt);

          print('✅ Sync exitoso - JWT recibido');
          print('   UID: ${payload['uid']}');
          print('   Email: ${payload['email']}');
          print('   Nombre: ${payload['name']}');
          print('   Username: ${payload['username']}');
          print('   Rol: ${payload['role']}');
          print('   Puntos: ${payload['points']}');
          print('   Streak: ${payload['streak']}');

          // Construir el JSON que espera UserModel
          final userJson = {
            'uid': payload['uid'],
            'email': payload['email'],
            'name': payload['name'],
            'username': payload['username'],
            'role': payload['role'],
            'points': payload['points'],
            'streak': payload['streak'],
          };

          // Devolver en el formato que ya usa AuthRepositoryImpl
          return {
            'token': jwt,       // 👈 antes leías backendResponse['token']
            'user': userJson,   // 👈 antes venía del backend; ahora del JWT
          };
        } else {
          print('❌ Respuesta exitosa pero sin jwt o success=false');
          throw ServerException('Respuesta del servidor inválida');
        }
      } else if (response.statusCode == 401) {
        throw AuthenticationException(data['message'] ?? 'Token de Firebase inválido');
      } else {
        throw ServerException(data['message'] ?? 'Error al sincronizar usuario');
      }
    } catch (e) {
      print('❌ ERROR inesperado en syncUser: $e');
      if (e is ServerException ||
          e is AuthenticationException ||
          e is NetworkException) {
        rethrow;
      }
      throw ServerException('Error inesperado: $e');
    }
  }

  @override
  Future<UserModel> getUserProfile(String jwtToken) async {
    try {
      print('🔵 DEBUG BackendDataSource - Obteniendo perfil del usuario');
      print('🔵 URL: $_baseUrl/me');
      print('🔵 JWT Token: ${jwtToken.substring(0, 20)}...');

      final response = await client.get(
        Uri.parse('$_baseUrl/me'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwtToken',
        },
      );

      print('🔵 Response Status: ${response.statusCode}');
      print('🔵 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        
        print('✅ Perfil obtenido exitosamente');
        return UserModel.fromJson(jsonData);
      } else if (response.statusCode == 401) {
        print('❌ Token JWT inválido o expirado');
        throw AuthenticationException('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else {
        final errorData = jsonDecode(response.body);
        final errorMessage = errorData['message'] ?? 'Error al obtener perfil';
        print('❌ Error: $errorMessage');
        throw ServerException(errorMessage);
      }
    } on http.ClientException catch (e) {
      print('❌ ERROR de red: $e');
      throw NetworkException('Error de conexión con el servidor');
    } on FormatException catch (e) {
      print('❌ ERROR de formato JSON: $e');
      throw ServerException('Respuesta del servidor inválida');
    } catch (e) {
      print('❌ ERROR inesperado en getUserProfile: $e');
      if (e is ServerException || 
          e is AuthenticationException || 
          e is NetworkException) {
        rethrow;
      }
      throw ServerException('Error inesperado: $e');
    }
  }

  @override
  Future<void> logoutUser(String jwtToken) async {
    try {
      print('🔵 DEBUG BackendDataSource - Cerrando sesión en backend');
      print('🔵 URL: $_baseUrl/logout');
      print('🔵 JWT Token: ${jwtToken.substring(0, 20)}...');

      final response = await client.post(
        Uri.parse('$_baseUrl/logout'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwtToken',
        },
      );

      print('🔵 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ Logout exitoso en backend');
        return;
      } else if (response.statusCode == 401) {
        // Token ya expirado, no es un error crítico
        print('⚠️ Token ya expirado en backend');
        return;
      } else {
        print('⚠️ Error al cerrar sesión en backend (${response.statusCode})');
        // No lanzar excepción, continuar con logout local
        return;
      }
    } catch (e) {
      print('⚠️ ERROR en logoutUser (no crítico): $e');
      // No lanzar excepción, permitir que el logout local continúe
      return;
    }
  }

  @override
  Future<void> deleteUser(String jwtToken) async {
    try {
      print('🔵 DEBUG BackendDataSource - Eliminando usuario en backend');
      print('🔵 URL: $_baseUrl/me');
      print('🔵 JWT Token: ${jwtToken.substring(0, 20)}...');

      final response = await client.delete(
        Uri.parse('$_baseUrl/me'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwtToken',
        },
      );

      print('🔵 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ Eliminación exitosa en backend');
        return;
      } else if (response.statusCode == 401) {
        // Token ya expirado, no es un error crítico
        print('⚠️ Token ya expirado en backend');
        return;
      } else {
        print('⚠️ Error al borrar cuenta en backend (${response.statusCode})');
        // No lanzar excepción, continuar con logout local
        return;
      }
    } catch (e) {
      print('⚠️ ERROR en deleteUser (no crítico): $e');
      // No lanzar excepción, permitir que el logout local continúe
      return;
    }
  }

}
