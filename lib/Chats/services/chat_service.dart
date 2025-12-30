// chat_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../session_manager.dart';
import '../entities/chat.dart';
import '../entities/message.dart';
import '../entities/user.dart';

class ChatService {
  static const String baseUrl = 'https://tu-api.com';

  /// Listar chats del usuario
  static Future<List<Chat>> getChats(User currentUser) async {
    final token = await SessionManager.getToken();
    if (token == null) throw Exception('Token no disponible');

    final uri = Uri.parse('${SessionManager.apiURI.replaceAll("/users", "")}/chats');
    final res = await http.get(uri, headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    });

    if (res.statusCode != 200) throw Exception('Error al obtener chats: ${res.statusCode}');

    final List<dynamic> data = jsonDecode(res.body);
    return data.map((json) => Chat.fromJson(json, currentUser)).toList();
  }

  /// Obtener mensajes de un chat
  static Future<List<Message>> getMessages(String chatId, User currentUser, {int limit = 50}) async {
    final token = await SessionManager.getToken();
    if (token == null) throw Exception('Token no disponible');

    final uri = Uri.parse(
      '${SessionManager.apiURI.replaceAll("/users", "")}/chats/$chatId/messages?limit=$limit',
    );
    final res = await http.get(uri, headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    });

    if (res.statusCode != 200) throw Exception('Error al obtener mensajes: ${res.statusCode}');

    final List<dynamic> data = jsonDecode(res.body);
    return data.map((m) {
      final sender = (m['sender_id'] ?? currentUser.id) == currentUser.id
          ? currentUser
          : User.fromJson(m['sender'] ?? {});
      final receiver = sender.id == currentUser.id
          ? User.fromJson(m['receiver'] ?? {})
          : currentUser;
      return Message.fromJson(json: m, sender: sender, receiver: receiver);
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
    final token = await SessionManager.getToken();
    if (token == null) throw Exception('Token no disponible');

    final uri = Uri.parse('${SessionManager.apiURI.replaceAll("/users", "")}/chats/$chatId/messages');
    final body = jsonEncode({'content': content, 'media': media ?? []});

    final res = await http.post(uri, headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    }, body: body);

    if (res.statusCode != 201) throw Exception('Error al enviar mensaje: ${res.statusCode}');

    final jsonResp = jsonDecode(res.body);
    return Message.fromJson(json: jsonResp, sender: sender, receiver: receiver);
  }

  /// Marcar chat como leído
  static Future<void> markChatAsRead(String chatId) async {
    final token = await SessionManager.getToken();
    if (token == null) throw Exception('Token no disponible');

    final uri = Uri.parse('${SessionManager.apiURI.replaceAll("/users", "")}/chats/$chatId/read');
    final res = await http.put(uri, headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    });

    if (res.statusCode != 200) throw Exception('Error al marcar chat como leído: ${res.statusCode}');
  }
}
