import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/network/api_config.dart';

class SessionManager {
  static bool _isLoggedIn = false;
  static bool get isLoggedIn => _isLoggedIn;

  static final _secureStorage = const FlutterSecureStorage();
  static String get apiURI => ApiConfig.apiUsers;
  static const String _tokenKey = 'jwt_token';

  static void login() => _isLoggedIn = true;
  static void logout() => _isLoggedIn = false;

  static Future<String?> getToken() async {
    try {
      final token = await _secureStorage.read(key: _tokenKey);
      if (token != null) {
        debugPrint('✅ SessionManager.getToken: Token recuperado (${token.substring(0, 20)}...)');
      } else {
        debugPrint('⚠️ SessionManager.getToken: No hay token guardado');
      }
      return token;
    } catch (e) {
      debugPrint('❌ SessionManager.getToken: Error leyendo token: $e');
      return null;
    }
  }

  static Future<void> saveToken(String token) async {
    try {
      debugPrint('🔵 SessionManager.saveToken: Guardando token');
      debugPrint('   Key: $_tokenKey');
      debugPrint('   Token: ${token.substring(0, 30)}...');
      await _secureStorage.write(key: _tokenKey, value: token);
      debugPrint('✅ SessionManager.saveToken: Token guardado correctamente');
    } catch (e) {
      debugPrint('❌ SessionManager.saveToken: Error guardando token: $e');
    }
  }

  static Future<void> deleteToken() async {
    await _secureStorage.delete(key: _tokenKey);
  }

  static Future<http.Response> getWithAuth(String url) async {
    debugPrint('🔵 SessionManager.getWithAuth: Iniciando petición a $url');
    final token = await getToken();
    if (token == null || token.isEmpty) {
      debugPrint('⚠️ SessionManager.getWithAuth: No token available');
    } else {
      debugPrint('✅ SessionManager.getWithAuth: Token disponible (${token.substring(0, 20)}...)');
      debugPrint('   Token: ${token.substring(0, 30)}...');
    }
    return http.get(Uri.parse(url), headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${token ?? ''}',
    });
  }

  static Future<http.Response> postWithAuth(String url, Map<String, dynamic> body) async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      debugPrint('⚠️ SessionManager.postWithAuth: No token available');
    }
    return http.post(Uri.parse(url), headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${token ?? ''}',
    }, body: jsonEncode(body));
  }

  static Future<http.Response> putWithAuth(String url, Map<String, dynamic> body) async {
    final token = await getToken() ?? '';
    return http.put(Uri.parse(url), headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    }, body: jsonEncode(body));
  }

  static Future<http.Response> deleteWithAuth(String url) async {
    final token = await getToken() ?? '';
    return http.delete(Uri.parse(url), headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    });
  }

  static Future<void> logoutComplete() async {
    try {
      final token = await getToken();
      if (token != null) {
        await postWithAuth('$apiURI/logout', {});
      }
      await FirebaseAuth.instance.signOut();
      await GoogleSignIn().signOut();
      await deleteToken();
      logout();
    } catch (_) {}
  }

  static Future<Map<String, dynamic>?> getUserById(String id) async {
    try {
      final url = '$apiURI/$id';
      print('DEBUG: Fetching user from $url');
      final response = await getWithAuth(url);
      print('DEBUG: getUserById response status: ${response.statusCode}');
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded.containsKey('data') && decoded['data'] is Map) {
          return Map<String, dynamic>.from(decoded['data']);
        }
        return decoded is Map<String, dynamic> ? decoded : null;
      } else {
        print('DEBUG: getUserById failed with body: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error fetching user by id: $e');
    }
    return null;
  }

  static Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final response = await getWithAuth('$apiURI/me');
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded.containsKey('data') && decoded['data'] is Map) {
          return Map<String, dynamic>.from(decoded['data']);
        }
        return decoded is Map<String, dynamic> ? decoded : {};
      }
    } catch (e) {
      debugPrint('Error fetching user profile: $e');
    }
    return {};
  }
}
