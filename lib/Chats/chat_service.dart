// chat_service.dart
import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../core/network/api_config.dart';
import 'chat.dart';
import 'message.dart';
import 'user.dart';

class ChatService {
  static String get baseUrl => ApiConfig.baseUrl;

  static String jwtToken = '';
  static IO.Socket? _socket;
  static final List<Function(Map<String, dynamic>)> _listeners = [];
  static String? activeChatId;

  static void setToken(String token) {
    jwtToken = token;
    _initSocket();
  }

  static void disconnect() {
    _socket?.disconnect();
    _socket = null;
    jwtToken = '';
  }

  /// Inicializar socket con JWT
  static void _initSocket() {
    _socket?.disconnect();
    _socket = IO.io(
      baseUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .setAuth({'token': jwtToken})
          .build(),
    );

    _socket!.onConnect((_) {});
    _socket!.onDisconnect((_) {});

    _socket!.on('new_message', (data) {
      // Confirmar recepción al servidor
      final messageId = data['message']?['message_id'] ?? data['message_id'];
      if (messageId != null) {
        _socket!.emit('message_received', {'message_id': messageId});
      }

      for (var listener in List.from(_listeners)) {
        listener(data);
      }
    });

    _socket!.connect();
  }

  /// Escuchar nuevos mensajes
  static void onNewMessage(Function(Map<String, dynamic>) callback) {
    if (!_listeners.contains(callback)) {
      _listeners.add(callback);
    }
  }

  /// Escuchar cualquier evento del socket
  static void onEvent(String eventName, Function(Map<String, dynamic>) callback) {
    _socket?.on(eventName, (data) {
      if (data is Map<String, dynamic>) {
        callback(data);
      }
    });
  }

  /// Dejar de escuchar mensajes
  static void removeListener(Function(Map<String, dynamic>) callback) {
    _listeners.remove(callback);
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

  /// POST /api/chats
  /// Inicia un chat con otro usuario enviando su username o id
  static Future<Chat> createChat(String username, String userId, User currentUser, {String? productId}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/chats'),
      headers: {
        'Authorization': 'Bearer $jwtToken',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'username': username,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      // El backend suele devolver el objeto chat creado o existente
      return Chat.fromJson(data['data'] ?? data, currentUser);
    } else {
      print('❌ Error al crear chat: ${response.statusCode}');
      print('❌ Response body: ${response.body}');
      try {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Error al crear chat (${response.statusCode})');
      } catch (_) {
        throw Exception('Error al crear chat: ${response.statusCode}');
      }
    }
  }

  /// Registrar token de FCM
  static Future<void> registerFcmToken(String token) async {
    if (jwtToken.isEmpty) return;
    try {
      await http.post(
        Uri.parse('$baseUrl/api/notifications/token'),
        headers: {
          'Authorization': 'Bearer $jwtToken',
          'Content-Type': 'application/json',
        },
        body: json.encode({'token': token}),
      );
    } catch (e) {
      // Error silencioso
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
        final senderData = m['sender'];
        final receiverData = m['receiver'];
        
        final sender = m['sender_id'] == currentUserId 
            ? User(id: currentUserId, username: '') 
            : (senderData != null ? User.fromJson(senderData) : User(id: m['sender_id']?.toString() ?? '', username: 'Unknown'));
            
        final receiver = sender.id == currentUserId 
            ? (receiverData != null ? User.fromJson(receiverData) : User(id: '', username: 'Unknown'))
            : User(id: currentUserId, username: '');
            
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
