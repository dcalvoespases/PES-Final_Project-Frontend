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
      await secureStorage.write(key: _tokenKey, value: token.token);
      await secureStorage.write(
        key: _expiryKey,
        value: token.expiryDate.toIso8601String(),
      );
    } catch (e) {
      throw CacheException('Error al guardar token: ${e.toString()}');
    }
  }

  @override
  Future<AuthTokenModel?> getCachedToken() async {
    try {
      final token = await secureStorage.read(key: _tokenKey);
      final expiryStr = await secureStorage.read(key: _expiryKey);

      if (token == null || expiryStr == null) {
        return null;
      }

      return AuthTokenModel(
        token: token,
        expiryDate: DateTime.parse(expiryStr),
      );
    } catch (e) {
      throw CacheException('Error al leer token: ${e.toString()}');
    }
  }

  @override
  Future<void> clearToken() async {
    try {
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
}
