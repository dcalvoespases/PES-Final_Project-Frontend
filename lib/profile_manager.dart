import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

final String? apiIP = dotenv.env['apiIP'];

final String apiURI = 'http://$apiIP:3001/api';


class ProfileManager {

  static Future<http.Response> sendLanguage(String? language, String? JWT) async {
  return http.put(
    Uri.parse('$apiURI/users/language'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $JWT'
    },
    body: jsonEncode({ "newLanguage": language}),
  );
  }
}