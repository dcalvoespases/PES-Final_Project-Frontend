import 'package:http/http.dart' as http;
import 'dart:convert';

class ProfileManager {

  static final String apiURI = 'http://172.20.176.1:3001/api/users/language';

  static Future<http.Response> sendLanguage(String? language, String? JWT) async {
  return http.put(
    Uri.parse(apiURI),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $JWT'
    },
    body: jsonEncode({ "newLanguage": language}),
  );
  }
}