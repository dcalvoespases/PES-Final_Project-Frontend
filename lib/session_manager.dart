import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:jwt_decode/jwt_decode.dart';

class SessionManager {
  static bool _isLoggedIn = false;

  static bool get isLoggedIn => _isLoggedIn;

  static final String? apiIP = dotenv.env['apiIP'];

  static final String apiURI = 'http://$apiIP:3001/api/users';

  static final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  static const String _tokenKey = 'jwt_token';
  static const String _jwtTokenExpiry = 'expiryDate';

  static void login() {
    _isLoggedIn = true;
  }

  static Future<void> logout() async {
    try {
      final googleSignIn = GoogleSignIn();
  // (no need to cache currentUser here)
      // Simplificar: desconectar Google si hay sesión activa
      if (await googleSignIn.isSignedIn()) {
        await googleSignIn.signOut();
      }

      // Cerrar sesión de Firebase
      await FirebaseAuth.instance.signOut();

      await logoutCall();

      // Borrar token guardado (si existe)
    } catch (e) {
      return;
    }
    _isLoggedIn = false;
  }

  static Future<int> sendFireBaseToken(String? idToken) async {
    http.Response response = await http.post(
      Uri.parse('$apiURI/sync'),
      headers: {
        if (idToken != null) 'Authorization': 'Bearer $idToken'
      },
    );

    int success = 1;

    if (response.statusCode == 200) {
      try {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final String? token = data['jwt'] as String?;
        final String? expDate = data['expiryDate'] as String?;
        if (token != null && token.isNotEmpty && expDate != null && expDate.isNotEmpty) {
          await validateAndStoreToken(token);
        } else {success = 0;}
      } catch (e) {
        success = 0;
      }
    } else {
      success = 0;
    }
    return success;
  }

  static Future<int> sendUserInfo(String? idToken, {String? name, String? email, String? username}) async {
    http.Response response = await http.post(
      Uri.parse('$apiURI/sync'),
      headers: {
        'Content-Type': 'application/json',
        if (idToken != null) 'Authorization': 'Bearer $idToken'
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'username': username,
      }),
    );

    int success = 1;

    if (response.statusCode == 201) {
      try {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final String? token = data['jwt'] as String?;
        final String? expDate = data['expiryDate'] as String?;
        if (token != null && token.isNotEmpty && expDate != null && expDate.isNotEmpty) {
          await validateAndStoreToken(token);
        } else {success = 0;}
      } catch (e) {
        success = 0;
      }
    } else {
      success = 0;
    }
    return success;
  }

  // Guardar token JWT
  static Future<void> saveToken(String token, String expDate) async {
    await _secureStorage.write(key: _tokenKey, value: token);
    await _secureStorage.write(key: _jwtTokenExpiry, value: expDate);
  }

  // Leer token JWT (null si no existe)
  static Future<String?> getToken() async {
    final token = await _secureStorage.read(key: _tokenKey);
    // Comprobar expiración
    if (token != null && Jwt.isExpired(token)) {
      await sendFireBaseToken(await FirebaseAuth.instance.currentUser?.getIdToken());
    }
    return await _secureStorage.read(key: _tokenKey);
  }

  // Borrar token (logout)
  static Future<void> deleteToken() async {
    await _secureStorage.delete(key: _tokenKey);
    await _secureStorage.delete(key: _jwtTokenExpiry);
  }

  // Adjuntar token guardado a una petición GET
  static Future<http.Response> getWithAuth(String url) async {
    final token = await getToken();
    return http.get(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
  }

  // Obtener información de usuario directamente del token.
  static Future<Map<String, dynamic>?> getUserInfoFromStoredToken() async {
    final token = await getToken();
    if (token == null) return null;

    Map<String, dynamic>? payload;
    // Intentar leer la clave simétrica desde .env (desarrollo) y verificar la firma
    final envSecret = dotenv.env['JWT_SECRET'];
    if (envSecret != null && envSecret.isNotEmpty) {
      payload = verifySignedJwtWithSymmetricKey(token, envSecret);
      if (payload == null) return null; // firma inválida
    } else {
      return null;
    }

    return {
      'uid' : payload['uid'],
      'email': payload['email'],
      'name': payload['name'],
      'surname' : payload['surname'],
      'profile_picture' : payload['profile_picture'],
      'username': payload['username'],
      'role' : payload['role'],
      'points' : payload['points'],
      'streak' : payload['streak'],
    };
  }

  /// Verifica un JWT firmado (JWS) con clave simétrica.
  /// Devuelve los claims como Map si la verificación es correcta, o null si falla.
  static Map<String, dynamic>? verifySignedJwtWithSymmetricKey(String token, String secret) {
    try {
      final jwt = JWT.verify(token, SecretKey(secret));
      final payload = jwt.payload;
      if (payload is Map<String, dynamic>) return payload;
      return {'sub': payload};
    } catch (_) {
      return null;
    }
  }

  /// Verifica la firma del token y, si es válido,
  /// guarda el token y su expiración en secure storage. Devuelve true si se ha guardado.
  static Future<bool> validateAndStoreToken(String token) async {
    String? secret = dotenv.env['JWT_SECRET'];;
    if (secret == null || secret.isEmpty) {
      // No hay secret disponible para verificar
      return false;
    }

    final payload = verifySignedJwtWithSymmetricKey(token, secret);
    if (payload == null) return false; // firma inválida

    // Obtener exp del payload si existe
    String expDateString = '';
    try {
      final exp = payload['exp'];
      if (exp != null) {
        final int expInt = exp is int ? exp : int.parse(exp.toString());
        final expiry = DateTime.fromMillisecondsSinceEpoch(expInt * 1000);
        expDateString = expiry.toIso8601String();
      }
    } catch (_) {
      expDateString = '';
    }

    await saveToken(token, expDateString);
    return true;
  }

  // Añadir este método en SessionManager
  static Future<http.Response> putWithAuth(String url, Map<String, dynamic> body) async {
    final token = await getToken();
    
    if (token == null) {
      throw Exception('No token available');
    }

    return await http.put(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );
  }
  
  /// Restaura la sesión si hay un token en secure storage.
  /// Devuelve true si la sesión se ha reestablecido (token válido o refrescado).
  static Future<bool> restoreSession() async {
    final token = await getToken();
    if (token == null) return false;

    // Si el token no está expirado, comprobar firma (si hay secret) y aceptar.
    final bool expired = Jwt.isExpired(token);

    if (!expired) {
      final envSecret = dotenv.env['JWT_SECRET'];
      if (envSecret != null && envSecret.isNotEmpty) {
        final payload = verifySignedJwtWithSymmetricKey(token, envSecret);
        if (payload == null) {
          // firma inválida: eliminar token
          await deleteToken();
          return false;
        }
      }

      _isLoggedIn = true;
      return true;
    }

    // Si el token está expirado, intentar refrescar llamando al backend con el idToken de Firebase
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        final idToken = await currentUser.getIdToken();
        final res = await sendFireBaseToken(idToken);
        if (res == 1) {
          _isLoggedIn = true;
          return true;
        }
      }
    } catch (e) {
      // ignore
    }

    // No se pudo restaurar la sesión
    await deleteToken();
    return false;
  }

  static Future<bool> logoutCall() async {
  try {
    final token = await getToken();
    if (token == null) {
      return true; 
    }
    final response = await http.post(
      Uri.parse('$apiURI/logout'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    await deleteToken();
    if (response.statusCode == 200) {
      return true;
    } else {
      return true;
    }
  } catch (e) {
    return true;
  }
}
  
}
