// chat_service.dart
import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../core/network/api_config.dart';
import '../core/services/offline_sync_service.dart';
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
    if (jwtToken == token && _socket != null && _socket!.connected) {
      return;
    }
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
    if (jwtToken.isEmpty) {
      print('⚠️ ChatService: No se puede inicializar socket sin token');
      return;
    }

    print('🔌 ChatService: Inicializando socket en $baseUrl');
    _socket?.disconnect();
    _socket = IO.io(
      baseUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .setAuth({'token': jwtToken})
          .build(),
    );

    _socket!.onConnect((_) {
      print('✅ ChatService: Socket conectado');
    });

    _socket!.onConnectError((data) {
      print('❌ ChatService: Error de conexión socket: $data');
    });

    _socket!.onDisconnect((_) {
      print('🔌 ChatService: Socket desconectado');
    });

    // Listener genérico para depuración
    _socket!.onAny((event, data) {
      print('🔍 ChatService: Evento recibido [$event]: $data');
    });

    _socket!.on('new_message', (data) {
      print('📩 ChatService: Nuevo mensaje recibido vía socket: $data');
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
    if (jwtToken.isEmpty) {
      print('DEBUG: ChatService.getChats - ERROR: jwtToken está vacío');
      return [];
    }
    print('DEBUG: ChatService.getChats - Solicitando chats a $baseUrl/api/chats');
    final response = await http.get(
      Uri.parse('$baseUrl/api/chats'),
      headers: {'Authorization': 'Bearer $jwtToken'},
    );

    print('DEBUG: ChatService.getChats - Status: ${response.statusCode}');
    if (response.statusCode == 200) {
      print('DEBUG: ChatService.getChats - Body: ${response.body}');
      final dynamic decoded = json.decode(response.body);
      List<dynamic> data = [];
      if (decoded is Map<String, dynamic>) {
        data = decoded['data'] ?? [];
      } else if (decoded is List) {
        data = decoded;
      }
      
      print('DEBUG: ChatService.getChats - Datos recibidos: ${data.length} items');
      
      // Guardar en caché offline para persistencia
      try {
        final List<Map<String, dynamic>> chatsJson = data.map((e) => e as Map<String, dynamic>).toList();
        await OfflineSyncService.saveChatsToCache(chatsJson);
      } catch (e) {
        print('⚠️ Error al guardar chats en caché: $e');
      }

      return data.map((json) => Chat.fromJson(json, currentUser)).toList();
    } else {
      print('DEBUG: ChatService.getChats - Error body: ${response.body}');
      throw Exception('Error al cargar chats: ${response.statusCode}');
    }
  }

  /// POST /api/chats
  /// Inicia un chat con otro usuario enviando su username o id
  static Future<Chat> createChat(String username, String userId, User currentUser, {String? productId}) async {
    final payload = {
      'username': username,
    };
    
    print('DEBUG: POST /api/chats payload: $payload');

    final response = await http.post(
      Uri.parse('$baseUrl/api/chats'),
      headers: {
        'Authorization': 'Bearer $jwtToken',
        'Content-Type': 'application/json',
      },
      body: json.encode(payload),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      // El backend suele devolver {"success": true, "chat": {...}} o {"data": {...}}
      final chatData = data['chat'] ?? data['data'] ?? data;
      return Chat.fromJson(chatData, currentUser);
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
  static Future<List<Message>> fetchMessages(String chatId, String currentUserId, {int limit = 50, String? before}) async {
    String url = '$baseUrl/api/chats/$chatId/messages?limit=$limit';
    if (before != null) {
      url += '&before=$before';
    }
    
    final response = await http.get(
      Uri.parse(url),
      headers: {'Authorization': 'Bearer $jwtToken'},
    );

    print('DEBUG: fetchMessages status: ${response.statusCode}');
    if (response.statusCode == 200) {
      print('DEBUG: fetchMessages body: ${response.body}');
      final dynamic decoded = json.decode(response.body);
      List<dynamic> data = [];
      if (decoded is Map<String, dynamic>) {
        data = decoded['data'] ?? decoded['messages'] ?? [];
      } else if (decoded is List) {
        data = decoded;
      }
      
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

    if (response.statusCode == 201 || response.statusCode == 200) {
      final jsonResp = json.decode(response.body);
      // Manejar posibles wrappers {"success": true, "data": {...}} o {"message": {...}}
      final msgData = jsonResp['message'] ?? jsonResp['data'] ?? jsonResp;
      
      final sender = User(id: senderId, username: '');
      final receiver = User(id: receiverId, username: '');
      return Message.fromJson(json: msgData, sender: sender, receiver: receiver);
    } else {
      throw Exception('Error al enviar mensaje: ${response.statusCode}');
    }
  }

  /// PATCH /api/chats/:chatId/read
  static Future<void> markChatAsRead(String chatId) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/api/chats/$chatId/read'),
      headers: {'Authorization': 'Bearer $jwtToken'},
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      // Notificar al socket que hemos leído los mensajes
      _socket?.emit('mark_as_read', {'chat_id': chatId});
    } else {
      throw Exception('Error al marcar mensajes como leídos: ${response.statusCode}');
    }
  }
}
