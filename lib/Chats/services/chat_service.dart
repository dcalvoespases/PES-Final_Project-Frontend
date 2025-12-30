// chat_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../session_manager.dart';
import '../entities/chat.dart';
import '../entities/message.dart';
import '../entities/user.dart';

class ChatService {
  static const String baseUrl = 'http://localhost:3001/api';

  static const Duration _timeout = Duration(seconds: 15);

  /// Helpers internos

  static Future<String> _requireToken() async {
    final token = await SessionManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('JWT no disponible');
    }
    return token;
  }

  static Uri _buildUri(String path) {
    final base = SessionManager.apiURI.replaceAll('/users', '');
    return Uri.parse('$base$path');
  }

  static Map<String, String> _headers(String token) => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

  static List<dynamic> _decodeList(http.Response res) {
    final decoded = jsonDecode(res.body);
    if (decoded is! List) {
      throw Exception('Respuesta inesperada del backend');
    }
    return decoded;
  }

  static Map<String, dynamic> _decodeMap(http.Response res) {
    final decoded = jsonDecode(res.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Respuesta inesperada del backend');
    }
    return decoded;
  }



  /// API

  /// Listar chats del usuario
  static Future<List<Chat>> getChats(User currentUser) async {
    final token = await _requireToken();
    final uri = _buildUri('/chats');

    final res = await http
        .get(uri, headers: _headers(token))
        .timeout(_timeout);

    if (res.statusCode != 200) {
      throw Exception('Error al obtener chats (${res.statusCode})');
    }

    final data = _decodeList(res);

    return data
        .map((json) => Chat.fromJson(
              Map<String, dynamic>.from(json),
              currentUser,
            ))
        .toList();
  }

  /// Obtener mensajes de un chat
  static Future<List<Message>> getMessages(
    String chatId,
    User currentUser, {
    int limit = 50,
  }) async {
    final token = await _requireToken();
    final uri = _buildUri('/chats/$chatId/messages?limit=$limit');

    final res = await http
        .get(uri, headers: _headers(token))
        .timeout(_timeout);

    if (res.statusCode != 200) {
      throw Exception('Error al obtener mensajes (${res.statusCode})');
    }

    final data = _decodeList(res);

    return data.map((raw) {
      final m = Map<String, dynamic>.from(raw);

      final sender = (m['sender_id'] == currentUser.id)
          ? currentUser
          : User.fromJson(Map<String, dynamic>.from(m['sender'] ?? {}));

      final receiver = sender.id == currentUser.id
          ? User.fromJson(Map<String, dynamic>.from(m['receiver'] ?? {}))
          : currentUser;

      return Message.fromJson(
        json: m,
        sender: sender,
        receiver: receiver,
      );
    }).toList();
  }

  /// Enviar mensaje
  static Future<Message> sendMessage(
    String chatId,
    String content,
    User sender,
    User receiver, {
    List<String>? media,
  }) async {
    final token = await _requireToken();
    final uri = _buildUri('/chats/$chatId/messages');

    final body = jsonEncode({
      'content': content,
      'media': media ?? [],
    });

    final res = await http
        .post(uri, headers: _headers(token), body: body)
        .timeout(_timeout);

    if (res.statusCode != 201) {
      throw Exception('Error al enviar mensaje (${res.statusCode})');
    }

    final jsonResp = _decodeMap(res);

    return Message.fromJson(
      json: jsonResp,
      sender: sender,
      receiver: receiver,
    );
  }

  /// Marcar chat como leído
  static Future<void> markChatAsRead(String chatId) async {
    final token = await _requireToken();
    final uri = _buildUri('/chats/$chatId/read');

    final res = await http
        .put(uri, headers: _headers(token))
        .timeout(_timeout);

    if (res.statusCode != 200) {
      throw Exception('Error al marcar chat como leído (${res.statusCode})');
    }
  }
}
