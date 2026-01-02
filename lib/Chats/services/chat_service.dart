// chat_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../session_manager.dart';
import '../entities/chat.dart';
import '../entities/message.dart';
import '../entities/user.dart';

class ChatService {
  static const String baseUrl = 'http://localhost:3001/api';
  static String? _token;
  static String? activeChatId;

  static const Duration _timeout = Duration(seconds: 15);

  static void setToken(String token) {
    _token = token;
  }

  static void disconnect() {
    _token = null;
    activeChatId = null;
  }

  /// Helpers internos

  static Future<String> _requireToken() async {
    if (_token != null) return _token!;
    final token = await SessionManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('JWT no disponible');
    }
    _token = token;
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

  static Future<void> registerFcmToken(String fcmToken) async {
    final token = await _requireToken();
    final uri = _buildUri('/users/fcm-token');
    await http.post(uri, headers: _headers(token), body: jsonEncode({'fcmToken': fcmToken}));
  }

  static Future<Chat> createChat(
    String targetUsername, 
    String otherUserId, 
    User currentUser, {
    String? productId,
  }) async {
    final token = await _requireToken();
    final uri = _buildUri('/chats');
    final res = await http.post(uri, headers: _headers(token), body: jsonEncode({
      'otherUserId': otherUserId,
      'productId': productId,
    }));
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Error al crear chat');
    }
    final data = _decodeMap(res);
    return Chat.fromJson(data, currentUser);
  }

  static Future<Chat?> getChatBetween(String myUserId, String otherUserId, User currentUser) async {
    final token = await _requireToken();
    final uri = _buildUri('/chats/between/$otherUserId');
    final res = await http.get(uri, headers: _headers(token));
    
    if (res.statusCode == 404) return null;
    if (res.statusCode != 200) {
      throw Exception('Error al buscar chat entre usuarios');
    }
    
    final data = _decodeMap(res);
    return Chat.fromJson(data, currentUser);
  }

  static Future<Message> sendMessage(String chatId, String content, User sender, User receiver, {List<String>? media}) async {
    final token = await _requireToken();
    final uri = _buildUri('/chats/$chatId/messages');
    final res = await http.post(uri, headers: _headers(token), body: jsonEncode({
      'content': content,
      'media': media ?? [],
    }));
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Error al enviar mensaje');
    }
    return Message.fromJson(json: _decodeMap(res), sender: sender, receiver: receiver);
  }

  static Future<void> markChatAsRead(String chatId) async {
    final token = await _requireToken();
    final uri = _buildUri('/chats/$chatId/read');
    await http.post(uri, headers: _headers(token));
  }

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
}
