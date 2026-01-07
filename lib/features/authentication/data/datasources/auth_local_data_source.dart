import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decode/jwt_decode.dart';
import '../../../../core/error/exceptions.dart';
import '../models/auth_token_model.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  /// Guardar token JWT
  Future<void> cacheToken(AuthTokenModel token);

  /// Obtener token JWT guardado
  Future<AuthTokenModel?> getCachedToken();

  /// Eliminar token JWT
  Future<void> clearToken();

  /// Guardar datos del usuario
  Future<void> cacheUser(UserModel user);

  /// Obtener datos del usuario guardados
  Future<UserModel?> getCachedUser();

  /// Eliminar datos del usuario
  Future<void> clearUser();

  /// Limpiar toda la caché
  Future<void> clearAllCache();

  /// Verificar si el token es válido
  Future<bool> isTokenValid();

  // 🆕 NUEVOS MÉTODOS PARA PROFILE
  /// Obtener claims del JWT sin renovación
  Future<Map<String, dynamic>?> getBackendTokenClaims();

  /// Verificar si el token expira pronto
  Future<bool> isTokenExpiringSoon({int marginSeconds = 300});
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final FlutterSecureStorage secureStorage;

  static const String _tokenKey = 'jwt_token';
  static const String _expiryKey = 'jwt_expiry';
  static const String _userKey = 'user_data';

  AuthLocalDataSourceImpl({required this.secureStorage});

  @override
  Future<void> cacheToken(AuthTokenModel token) async {
    try {
      print('✅ Guardando token backend');
      print('   Token: ${token.token.substring(0, 30)}...');
      print('   Expiry: ${token.expiryDate.toIso8601String()}');

      await secureStorage.write(key: _tokenKey, value: token.token);
      await secureStorage.write(
        key: _expiryKey,
        value: token.expiryDate.toIso8601String(),
      );
    } catch (e) {
      print('❌ Error guardando token: $e');
      throw CacheException('Error al guardar token: ${e.toString()}');
    }
  }

  @override
  Future<AuthTokenModel?> getCachedToken() async {
    try {
      final token = await secureStorage.read(key: _tokenKey);
      final expiryStr = await secureStorage.read(key: _expiryKey);

      if (token == null || expiryStr == null) {
        print('❌ No hay token guardado');
        return null;
      }

      print('✅ Token recuperado: ${token.substring(0, 30)}...');
      return AuthTokenModel(
        token: token,
        expiryDate: DateTime.parse(expiryStr),
      );
    } catch (e) {
      print('❌ Error leyendo token: $e');
      throw CacheException('Error al leer token: ${e.toString()}');
    }
  }

  @override
  Future<void> clearToken() async {
    try {
      print('🔄 Limpiando token');
      await secureStorage.delete(key: _tokenKey);
      await secureStorage.delete(key: _expiryKey);
    } catch (e) {
      throw CacheException('Error al eliminar token: ${e.toString()}');
    }
  }

  @override
  Future<void> cacheUser(UserModel user) async {
    try {
      final jsonString = jsonEncode(user.toJson());
      await secureStorage.write(key: _userKey, value: jsonString);
    } catch (e) {
      throw CacheException('Error al guardar usuario: ${e.toString()}');
    }
  }

  @override
  Future<UserModel?> getCachedUser() async {
    try {
      final jsonString = await secureStorage.read(key: _userKey);
      if (jsonString == null) return null;

      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return UserModel.fromJson(json);
    } catch (e) {
      throw CacheException('Error al leer usuario: ${e.toString()}');
    }
  }

  @override
  Future<void> clearUser() async {
    try {
      await secureStorage.delete(key: _userKey);
    } catch (e) {
      throw CacheException('Error al eliminar usuario: ${e.toString()}');
    }
  }

  @override
  Future<void> clearAllCache() async {
    try {
      await clearToken();
      await clearUser();
    } catch (e) {
      throw CacheException('Error al limpiar caché: ${e.toString()}');
    }
  }

  @override
  Future<bool> isTokenValid() async {
    try {
      final tokenModel = await getCachedToken();
      if (tokenModel == null) return false;

      // Verificar expiración
      if (tokenModel.isExpired) {
        await clearToken();
        return false;
      }

      // Verificar que el token sea válido con jwt_decode
      try {
        Jwt.parseJwt(tokenModel.token);
        return true;
      } catch (e) {
        await clearToken();
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  // 🆕 NUEVOS MÉTODOS PARA PROFILE

  @override
  Future<Map<String, dynamic>?> getBackendTokenClaims() async {
    try {
      final tokenModel = await getCachedToken();
      if (tokenModel == null) {
        print('❌ No hay token para decodificar');
        return null;
      }

      final claims = Jwt.parseJwt(tokenModel.token);
      print('✅ Claims decodificadas:');
      print('   UID: ${claims['uid']}');
      print('   Email: ${claims['email']}');
      print('   Nombre: ${claims['name']}');
      print('   Rol: ${claims['role']}');
      print('   Puntos: ${claims['points']}');

      return claims;
    } catch (e) {
      print('❌ Error decodificando claims: $e');
      return null;
    }
  }

  @override
  Future<bool> isTokenExpiringSoon({int marginSeconds = 300}) async {
    try {
      final tokenModel = await getCachedToken();
      if (tokenModel == null) {
        print('❌ No hay token');
        return true;
      }

      final now = DateTime.now();
      final difference = tokenModel.expiryDate.difference(now).inSeconds;
      final isExpiring = difference < marginSeconds;

      print('⏱️ Token expira en: ${difference}s (margen: ${marginSeconds}s)');
      if (isExpiring) {
        print('⚠️ Token expirando pronto');
      }

      return isExpiring;
    } catch (e) {
      print('❌ Error verificando expiración: $e');
      return true;
    }
  }
}
