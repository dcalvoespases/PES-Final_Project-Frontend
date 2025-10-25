import 'package:http/http.dart' as http;
import 'dart:convert';

class SessionManager {
  static bool _isLoggedIn = false;

  static bool get isLoggedIn => _isLoggedIn;

  static final String apiURI = 'http://10.0.2.2:3001/api/users/sync';

  static void login() {
    _isLoggedIn = true;
  }

  static void logout() {
    _isLoggedIn = false;
  }

  static Future<http.Response> sendToken(String? idToken) async {
  return http.post(
    Uri.parse(apiURI),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $idToken'
    },
    body: jsonEncode({}),
  );
}

  static Future<http.Response> sendUserInfo(String? idToken, {String? name, String? email, String? username}) async {
  return http.post(
    Uri.parse(apiURI),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $idToken'
    },
    body: jsonEncode({
      'name': name,
      'email': email,
      'username': username,
    }),
  );
}

}
