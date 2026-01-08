import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/network/api_config.dart';
import 'core/di/injection_container.dart';
import 'features/authentication/data/datasources/auth_local_data_source.dart';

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
    String? token = await getToken();
    if (token == null || token.isEmpty) {
      debugPrint('⚠️ Token nulo en SecureStorage, intentando desde AuthLocalDataSource...');
      try {
        final authLocalDataSource = sl<AuthLocalDataSource>();
        final tokenModel = await authLocalDataSource.getCachedToken();
        if (tokenModel != null && tokenModel.token.isNotEmpty) {
          token = tokenModel.token;
          debugPrint('✅ Token recuperado desde AuthLocalDataSource cache');
          await saveToken(token);
        }
      } catch (e) {
        debugPrint('❌ Error accediendo a AuthLocalDataSource: $e');
      }
    }
    if (token == null || token.isEmpty) {
      debugPrint('❌ SessionManager.getWithAuth: No token available tras todos los fallbacks');
      token = '';
    } else {
      debugPrint('✅ SessionManager.getWithAuth: Token disponible (${token.substring(0, 20)}...)');
    }
    return http.get(Uri.parse(url), headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    });
  }

  static Future<http.Response> postWithAuth(String url, Map<String, dynamic> body) async {
    String? token = await getToken();
    if (token == null || token.isEmpty) {
      debugPrint('⚠️ Token nulo en SecureStorage, intentando desde AuthLocalDataSource...');
      try {
        final authLocalDataSource = sl<AuthLocalDataSource>();
        final tokenModel = await authLocalDataSource.getCachedToken();
        if (tokenModel != null && tokenModel.token.isNotEmpty) {
          token = tokenModel.token;
          debugPrint('✅ Token recuperado desde AuthLocalDataSource cache');
          await saveToken(token);
        }
      } catch (e) {
        debugPrint('❌ Error accediendo a AuthLocalDataSource: $e');
      }
    }
    if (token == null || token.isEmpty) {
      debugPrint('❌ SessionManager.postWithAuth: No token available tras todos los fallbacks');
      token = '';
    }
    return http.post(Uri.parse(url), headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    }, body: jsonEncode(body));
  }

  static Future<http.Response> putWithAuth(String url, Map<String, dynamic> body) async {
    String? token = await getToken();
    if (token == null || token.isEmpty) {
      debugPrint('⚠️ Token nulo en SecureStorage, intentando desde AuthLocalDataSource...');
      try {
        final authLocalDataSource = sl<AuthLocalDataSource>();
        final tokenModel = await authLocalDataSource.getCachedToken();
        if (tokenModel != null && tokenModel.token.isNotEmpty) {
          token = tokenModel.token;
          debugPrint('✅ Token recuperado desde AuthLocalDataSource cache');
          await saveToken(token);
        }
      } catch (e) {
        debugPrint('❌ Error accediendo a AuthLocalDataSource: $e');
      }
    }
    if (token == null || token.isEmpty) {
      debugPrint('❌ SessionManager.putWithAuth: No token available tras todos los fallbacks');
      token = '';
    }
    return http.put(Uri.parse(url), headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    }, body: jsonEncode(body));
  }

  static Future<http.Response> deleteWithAuth(String url) async {
    String? token = await getToken();
    if (token == null || token.isEmpty) {
      debugPrint('⚠️ Token nulo en SecureStorage, intentando desde AuthLocalDataSource...');
      try {
        final authLocalDataSource = sl<AuthLocalDataSource>();
        final tokenModel = await authLocalDataSource.getCachedToken();
        if (tokenModel != null && tokenModel.token.isNotEmpty) {
          token = tokenModel.token;
          debugPrint('✅ Token recuperado desde AuthLocalDataSource cache');
          await saveToken(token);
        }
      } catch (e) {
        debugPrint('❌ Error accediendo a AuthLocalDataSource: $e');
      }
    }
    if (token == null || token.isEmpty) {
      debugPrint('❌ SessionManager.deleteWithAuth: No token available tras todos los fallbacks');
      token = '';
    }
    return http.delete(Uri.parse(url), headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    });
  }

  /// Enviar una petición PUT multipart/form-data con autenticación.
  /// Útil para actualizar perfil con imagen o cualquier endpoint que reciba archivos.
  static Future<http.Response> putMultipartWithAuth(
    String url,
    Map<String, String> fields,
    {
      String fileFieldName = 'file',
      File? imageFile,
    }
  ) async {
    debugPrint('🔵 SessionManager.putMultipartWithAuth: Iniciando petición a $url');
    
    // Estrategia robusta de recuperación de token con múltiples fallbacks
    String? token = await getToken();
    if (token == null || token.isEmpty) {
      debugPrint('⚠️ Token nulo en SecureStorage, intentando desde AuthLocalDataSource...');
      try {
        final authLocalDataSource = sl<AuthLocalDataSource>();
        final tokenModel = await authLocalDataSource.getCachedToken();
        if (tokenModel != null && tokenModel.token.isNotEmpty) {
          token = tokenModel.token;
          debugPrint('✅ Token recuperado desde AuthLocalDataSource cache');
          // Sincronizar con secure storage
          await saveToken(token);
        }
      } catch (e) {
        debugPrint('❌ Error accediendo a AuthLocalDataSource: $e');
      }
    }
    
    if (token == null || token.isEmpty) {
      debugPrint('❌ SessionManager.putMultipartWithAuth: No token available tras todos los fallbacks');
      throw Exception('No hay token de autenticación');
    }
    
    debugPrint('✅ SessionManager.putMultipartWithAuth: Token disponible (${token.substring(0, 20)}...)');

    final request = http.MultipartRequest('PUT', Uri.parse(url));
    request.headers['Authorization'] = 'Bearer ${token ?? ''}';

    // Añadir campos
    fields.forEach((k, v) {
      request.fields[k] = v;
    });

    // Añadir archivo si existe
    if (imageFile != null) {
      try {
        final bytes = await imageFile.readAsBytes();
        if (bytes.length < 4) {
          throw Exception('Archivo de imagen inválido');
        }

        // Validar JPEG/PNG por magic bytes
        final isJpeg = bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF;
        final isPng = bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47;

        MediaType contentType;
        if (isJpeg) {
          contentType = MediaType('image', 'jpeg');
        } else if (isPng) {
          contentType = MediaType('image', 'png');
        } else {
          throw Exception('Formato de imagen no soportado. Solo JPEG y PNG.');
        }

        final fileName = imageFile.path.split(Platform.isWindows ? '\\' : '/').last;
        request.files.add(
          http.MultipartFile.fromBytes(
            fileFieldName,
            bytes,
            filename: fileName,
            contentType: contentType,
          ),
        );

        debugPrint('✅ Imagen adjuntada: $fileName (${contentType.mimeType})');
      } catch (e) {
        debugPrint('❌ Error adjuntando imagen: $e');
        rethrow;
      }
    } else {
      debugPrint('ℹ️ No se adjunta archivo en esta petición');
    }

    debugPrint('📤 Enviando Multipart PUT: campos=${request.fields.keys.toList()} archivos=${request.files.length}');
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    debugPrint('📥 Respuesta ${response.statusCode}: ${response.body}');
    return response;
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
