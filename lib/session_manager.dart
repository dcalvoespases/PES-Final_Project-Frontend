import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import 'core/network/api_config.dart';

/// Helper class para funciones legacy
/// NOTA: Esta clase está siendo migrada progresivamente a arquitectura BLoC
class SessionManager {
  static bool _isLoggedIn = false;
  static bool get isLoggedIn => _isLoggedIn;

  static String get apiIP => dotenv.env['apiIP'] ?? '10.0.2.2';
  static String get apiIPPort => dotenv.env['apiIPPort'] ?? '3001';
  static String get apiURI => ApiConfig.apiUsers;

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  static const String _tokenKey = 'jwt_token';

  // ========== MÉTODOS BÁSICOS ==========

  static void login() {
    _isLoggedIn = true;
  }

  static void logout() {
    _isLoggedIn = false;
  }

  /// Obtener token JWT almacenado
  static Future<String?> getToken() async {
    try {
      return await _secureStorage.read(key: _tokenKey);
    } catch (e) {
      debugPrint('Error al leer token: $e');
      return null;
    }
  }

  /// Guardar token JWT
  static Future<void> saveToken(String token) async {
    try {
      await _secureStorage.write(key: _tokenKey, value: token);
    } catch (e) {
      print('Error al guardar token: $e');
    }
  }

  /// Eliminar token JWT
  static Future<void> deleteToken() async {
    try {
      await _secureStorage.delete(key: _tokenKey);
    } catch (e) {
      print('Error al eliminar token: $e');
    }
  }

  // ========== MÉTODOS HTTP CON AUTENTICACIÓN ==========

  /// GET request con autenticación
  static Future<http.Response> getWithAuth(String url) async {
    final token = await getToken();
    
    if (token == null) {
      throw Exception('No hay token de autenticación');
    }

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      return response;
    } catch (e) {
      throw Exception('Error en la petición GET: $e');
    }
  }

  /// POST request con autenticación
  static Future<http.Response> postWithAuth(
    String url,
    Map<String, dynamic> body,
  ) async {
    final token = await getToken();
    
    if (token == null) {
      throw Exception('No hay token de autenticación');
    }

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      return response;
    } catch (e) {
      throw Exception('Error en la petición POST: $e');
    }
  }

  /// PUT request con autenticación
  static Future<http.Response> putWithAuth(
    String url,
    Map<String, dynamic> body,
  ) async {
    final token = await getToken();
    
    if (token == null) {
      throw Exception('No hay token de autenticación');
    }

    try {
      print('DEBUG SessionManager - URL: $url');
      print('DEBUG SessionManager - Body: $body');
      print('DEBUG SessionManager - Token: ${token.substring(0, 20)}...');

      final response = await http.put(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      print('DEBUG SessionManager - Status: ${response.statusCode}');
      print('DEBUG SessionManager - Response: ${response.body}');

      return response;
    } catch (e) {
      print('DEBUG SessionManager - Error: $e');
      throw Exception('Error en la petición PUT: $e');
    }
  }

  /// DELETE request con autenticación
  static Future<http.Response> deleteWithAuth(String url) async {
    final token = await getToken();
    
    if (token == null) {
      throw Exception('No hay token de autenticación');
    }

    try {
      final response = await http.delete(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      return response;
    } catch (e) {
      throw Exception('Error en la petición DELETE: $e');
    }
  }

  // ========== MÉTODOS DE AUTENTICACIÓN (LEGACY - Migrar a BLoC) ==========

  /// Sincronizar con backend (usado en login/register)
  static Future<Map<String, dynamic>> syncWithBackend(
    String firebaseToken, {
    Map<String, String>? userData,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$apiURI/sync'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $firebaseToken',
        },
        body: jsonEncode(userData ?? {}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        
        // Guardar token JWT del backend
        if (data['token'] != null) {
          await saveToken(data['token'] as String);
          login();
        }
        
        return data;
      } else {
        throw Exception('Error al sincronizar: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de sincronización: $e');
    }
  }

  /// Logout completo (Firebase + Backend + Local)
  static Future<void> logoutComplete() async {
    try {
      // 1. Logout en backend
      final token = await getToken();
      if (token != null) {
        try {
          await http.post(
            Uri.parse('$apiURI/logout'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          );
        } catch (e) {
          print('Error en logout backend: $e');
        }
      }

      // 2. Logout en Firebase
      try {
        await FirebaseAuth.instance.signOut();
      } catch (e) {
        print('Error en logout Firebase: $e');
      }

      // 3. Logout en Google
      try {
        final googleSignIn = GoogleSignIn();
        await googleSignIn.signOut();
      } catch (e) {
        print('Error en logout Google: $e');
      }

      // 4. Limpiar storage local
      await deleteToken();
      logout();

      print('Logout completado exitosamente');
    } catch (e) {
      print('Error en logout completo: $e');
      throw Exception('Error al cerrar sesión: $e');
    }
  }

  /// Obtener perfil del usuario
  static Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final response = await getWithAuth('$apiURI/me');

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else if (response.statusCode == 401) {
        throw Exception('Token inválido o expirado');
      } else {
        throw Exception('Error al obtener perfil: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al obtener perfil: $e');
    }
  }

  /// Obtener información pública de un usuario por su id
  /// Devuelve el JSON decodificado del usuario, o null si no se pudo obtener.
  static Future<Map<String, dynamic>?> getUserById(String id) async {
    if (id.isEmpty) return null;

    final url = '$apiURI/$id';

    try {
      final token = await getToken();
      http.Response response;

      if (token != null) {
        response = await http.get(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      } else {
        response = await http.get(Uri.parse(url), headers: {'Content-Type': 'application/json'});
      }

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['data'] != null) {
          final d = decoded['data'];
          if (d is Map) return d as Map<String, dynamic>;
        }
        if (decoded is Map) return decoded as Map<String, dynamic>;
      }

      return null;
    } catch (e) {
      print('Error getUserById: $e');
      return null;
    }
  }

  /// Actualizar idioma del usuario
  static Future<void> updateLanguage(String language) async {
    try {
      final response = await putWithAuth(
        '$apiURI/me/language',
        {'language': language},
      );

      if (response.statusCode != 200) {
        throw Exception('Error al actualizar idioma: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al actualizar idioma: $e');
    }
  }
}
