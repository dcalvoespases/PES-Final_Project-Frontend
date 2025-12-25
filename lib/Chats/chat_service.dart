// chat_service.dart
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;

import 'chat.dart';
import 'message.dart';
import 'user.dart';

class ChatService {
  static const String baseUrl = 'https://tu-api.com';
  static String jwtToken = '';
  static IO.Socket? _socket;

  static void setToken(String token) {
    jwtToken = token;
    _initSocket();
  }

  /// Inicializar socket con JWT
  static void _initSocket() {
    _socket?.disconnect();
    _socket = IO.io(
      baseUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .setExtraHeaders({'Authorization': 'Bearer $jwtToken'})
          .build(),
    );
    _socket!.connect();
  }

  /// Escuchar nuevos mensajes
  static void onNewMessage(Function(Map<String, dynamic>) callback) {
    _socket?.on('new_message', (data) => callback(data));
  }

  /// GET /api/chats
  static Future<List<Chat>> getChats(User currentUser) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/chats'),
      headers: {'Authorization': 'Bearer $jwtToken'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Chat.fromJson(json, currentUser)).toList();
    } else {
      throw Exception('Error al cargar chats: ${response.statusCode}');
    }
  }

  /// GET /api/chats/:chatId/messages
  static Future<List<Message>> fetchMessages(String chatId, String currentUserId, {int limit = 50}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/chats/$chatId/messages?limit=$limit'),
      headers: {'Authorization': 'Bearer $jwtToken'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((m) {
        final sender = m['sender_id'] == currentUserId ? User(id: currentUserId, username: '') : User.fromJson(m['sender']);
        final receiver = sender.id == currentUserId ? User.fromJson(m['receiver']) : User(id: currentUserId, username: '');
        return Message.fromJson(json: m, sender: sender, receiver: receiver);
      }).toList();
    } else {
      throw Exception('Error al cargar mensajes: ${response.statusCode}');
    }
  }

  /// POST /api/chats/:chatId/messages
  static Future<Message> sendMessage(String chatId, String text, String senderId, String receiverId, {List<String>? mediaUrls}) async {
    final body = json.encode({'content': text, 'media': mediaUrls ?? []});
    final response = await http.post(
      Uri.parse('$baseUrl/api/chats/$chatId/messages'),
      headers: {'Authorization': 'Bearer $jwtToken', 'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode == 201) {
      final jsonResp = json.decode(response.body);
      final sender = User(id: senderId, username: '');
      final receiver = User(id: receiverId, username: '');
      return Message.fromJson(json: jsonResp, sender: sender, receiver: receiver);
    } else {
      throw Exception('Error al enviar mensaje: ${response.statusCode}');
    }
  }

  /// PUT /api/chats/:chatId/read
  static Future<void> markChatAsRead(String chatId) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/chats/$chatId/read'),
      headers: {'Authorization': 'Bearer $jwtToken'},
    );

    if (response.statusCode != 200) {
      throw Exception('Error al marcar mensajes como leídos: ${response.statusCode}');
    }
  }
}
