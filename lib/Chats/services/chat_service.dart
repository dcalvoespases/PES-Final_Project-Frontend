// chat_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../session_manager.dart';
import '../../core/network/api_config.dart';
import '../entities/chat.dart';
import '../entities/message.dart';
import '../entities/user.dart';

class ChatService {
  static String get baseUrl => '${ApiConfig.baseUrl}/api';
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
    return Uri.parse('$baseUrl$path');
  }

  static Map<String, String> _headers(String token) {
    final headers = {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
    
    final apiKey = dotenv.env['AI_SERVICE_API_KEY'];
    if (apiKey != null && apiKey.isNotEmpty) {
      headers['x-api-key'] = apiKey;
    }
    
    return headers;
  }

  static List<dynamic> _decodeList(http.Response res) {
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map) {
        if (decoded.containsKey('data') && decoded['data'] is List) {
          return decoded['data'];
        }
        // Si el backend devuelve la lista en otra clave común
        if (decoded.containsKey('chats') && decoded['chats'] is List) {
          return decoded['chats'];
        }
        if (decoded.containsKey('messages') && decoded['messages'] is List) {
          return decoded['messages'];
        }
      }
      if (decoded is List) {
        return decoded;
      }
      print('DEBUG: Estructura de respuesta inesperada (List): ${res.body}');
      throw Exception('Estructura de respuesta inesperada');
    } catch (e) {
      print('DEBUG: Error al decodificar JSON (List): $e | Body: ${res.body}');
      if (res.body.contains('<!DOCTYPE html>') || res.body.contains('<html')) {
        throw Exception('El servidor devolvió HTML en lugar de JSON. ¿IP correcta?');
      }
      throw Exception('Respuesta inesperada del backend: ${res.body}');
    }
  }

  static Map<String, dynamic> _decodeMap(http.Response res) {
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map) {
        if (decoded.containsKey('data') && decoded['data'] is Map) {
          return Map<String, dynamic>.from(decoded['data']);
        }
        if (decoded.containsKey('chat') && decoded['chat'] is Map) {
          return Map<String, dynamic>.from(decoded['chat']);
        }
        if (decoded.containsKey('message') && decoded['message'] is Map) {
          return Map<String, dynamic>.from(decoded['message']);
        }
        return Map<String, dynamic>.from(decoded);
      }
      print('DEBUG: Estructura de respuesta inesperada (Map): ${res.body}');
      throw Exception('Estructura de respuesta inesperada');
    } catch (e) {
      print('DEBUG: Error al decodificar JSON (Map): $e | Body: ${res.body}');
      if (res.body.contains('<!DOCTYPE html>') || res.body.contains('<html')) {
        throw Exception('El servidor devolvió HTML en lugar de JSON. ¿IP correcta?');
      }
      throw Exception('Respuesta inesperada del backend: ${res.body}');
    }
  }

  /// API

  static Future<void> registerFcmToken(String fcmToken) async {
    try {
      final token = await _requireToken();
      final uri = _buildUri('/notifications/token');
      await http.post(uri, headers: _headers(token), body: jsonEncode({
        'token': fcmToken,
      }));
    } catch (e) {
      print('ChatService: Error al registrar token FCM: $e');
    }
  }

  static Future<Chat> createChat(
    String targetUsername, 
    String otherUserId, 
    User currentUser, {
    String? productId,
  }) async {
    final token = await _requireToken();
    final uri = _buildUri('/chats');
    
    // Si el username es "Usuario" o está vacío, y el ID no parece un UUID, 
    // quizás el ID sea en realidad el username.
    String effectiveUsername = targetUsername;
    if ((effectiveUsername.isEmpty || effectiveUsername == 'Usuario') && 
        !otherUserId.contains('-') && otherUserId.length < 25) {
      effectiveUsername = otherUserId;
    }

    final body = {
      'username': effectiveUsername,
      'userId': otherUserId,
      'participantId': otherUserId,
      if (productId != null) 'productId': productId,
    };

    print('DEBUG: Creando chat con URI: $uri');
    print('DEBUG: Body: ${jsonEncode(body)}');

    final res = await http.post(uri, headers: _headers(token), body: jsonEncode(body));

    if (res.statusCode != 200 && res.statusCode != 201) {
      print('DEBUG: Error al crear chat. Status: ${res.statusCode}, Body: ${res.body}');
      
      // Si falla con 404 USER_NOT_FOUND, intentamos solo con el username
      if (res.statusCode == 404 && res.body.contains('USER_NOT_FOUND')) {
        print('DEBUG: Reintentando creación de chat solo con username: $effectiveUsername');
        final res2 = await http.post(uri, headers: _headers(token), body: jsonEncode({
          'username': effectiveUsername,
          if (productId != null) 'productId': productId,
        }));
        
        if (res2.statusCode == 200 || res2.statusCode == 201) {
          final data = _decodeMap(res2);
          return Chat.fromJson(data, currentUser);
        }
      }
      
      throw Exception('Error al crear chat (${res.statusCode}): ${res.body}');
    }
    final data = _decodeMap(res);
    return Chat.fromJson(data, currentUser);
  }

  static Future<Chat?> getChatBetween(String myUserId, String otherUserId, User currentUser) async {
    final token = await _requireToken();
    
    try {
      final uri = _buildUri('/chats/between/$otherUserId');
      final res = await http.get(uri, headers: _headers(token));
      
      if (res.statusCode == 200) {
        final data = _decodeMap(res);
        return Chat.fromJson(data, currentUser);
      }
    } catch (e) {
      print('Error en getChatBetween: $e');
    }

    // Fallback: buscar en la lista de todos los chats
    return _findChatInList(currentUser, otherId: otherUserId);
  }

  static Future<Chat> getChatById(String chatId, User currentUser) async {
    final token = await _requireToken();
    final uri = _buildUri('/chats/$chatId');
    
    try {
      final res = await http.get(uri, headers: _headers(token));
      if (res.statusCode == 200) {
        final data = _decodeMap(res);
        return Chat.fromJson(data, currentUser);
      }
    } catch (e) {
      print('Error en getChatById: $e');
    }

    // Fallback: buscar en la lista de todos los chats
    final chat = await _findChatInList(currentUser, chatId: chatId);
    if (chat == null) throw Exception('Chat no encontrado');
    return chat;
  }

  static Future<Chat?> _findChatInList(User currentUser, {String? chatId, String? otherId}) async {
    try {
      final allChats = await getChats(currentUser);
      for (var chat in allChats) {
        if (chatId != null && chat.id == chatId) return chat;
        if (otherId != null && (chat.other.id == otherId || chat.other.username == otherId)) return chat;
      }
    } catch (e) {
      print('Error en _findChatInList: $e');
    }
    return null;
  }

  static Future<Message> sendMessage(String chatId, String content, User sender, User receiver, {List<String>? media}) async {
    final token = await _requireToken();
    final uri = _buildUri('/chats/$chatId/messages');
    
    final body = {
      'content': content,
      'message': content, // Algunos backends usan 'message'
      'text': content,    // Otros usan 'text'
      'media': media ?? [],
      'media_urls': media ?? [],
    };

    print('DEBUG: Enviando mensaje a $uri con body: $body');
    
    final res = await http.post(uri, headers: _headers(token), body: jsonEncode(body));
    
    if (res.statusCode != 200 && res.statusCode != 201) {
      print('DEBUG: Error al enviar mensaje. Status: ${res.statusCode}, Body: ${res.body}');
      throw Exception('Error al enviar mensaje (${res.statusCode}): ${res.body}');
    }
    
    final data = _decodeMap(res);
    return Message.fromJson(json: data, sender: sender, receiver: receiver);
  }

  static Future<void> markChatAsRead(String chatId) async {
    final token = await _requireToken();
    final uri = _buildUri('/chats/$chatId/read');
    // El backend sugiere PATCH, pero usamos un fallback por si acaso
    try {
      final res = await http.patch(uri, headers: _headers(token));
      if (res.statusCode == 405) {
        await http.put(uri, headers: _headers(token));
      }
    } catch (e) {
      print('Error al marcar como leído: $e');
    }
  }

  /// Listar chats del usuario
  static Future<List<Chat>> getChats(User currentUser) async {
    final token = await _requireToken();
    final uri = _buildUri('/chats');

    print('DEBUG: Intentando conectar a: $uri');
    try {
      final res = await http
          .get(uri, headers: _headers(token))
          .timeout(_timeout);

      if (res.statusCode != 200) {
        print('DEBUG: Error al obtener chats. Status: ${res.statusCode}, Body: ${res.body}');
        throw Exception('Error al obtener chats (${res.statusCode})');
      }

      final data = _decodeList(res);
      print('DEBUG: Se obtuvieron ${data.length} chats');

      return data
          .map((json) => Chat.fromJson(
                Map<String, dynamic>.from(json),
                currentUser,
              ))
          .toList();
    } catch (e) {
      print('DEBUG: Error en getChats: $e');
      rethrow;
    }
  }

  /// Obtener mensajes de un chat con soporte para paginación
  static Future<List<Message>> getMessages(
    String chatId,
    User currentUser, {
    int limit = 50,
    String? before,
  }) async {
    final token = await _requireToken();
    String url = '/chats/$chatId/messages?limit=$limit';
    if (before != null && before.isNotEmpty) {
      url += '&before=$before';
    }
    
    final uri = _buildUri(url);

    final res = await http
        .get(uri, headers: _headers(token))
        .timeout(_timeout);

    if (res.statusCode != 200) {
      throw Exception('Error al obtener mensajes (${res.statusCode})');
    }

    final data = _decodeList(res);

    return data.map((raw) {
      final m = Map<String, dynamic>.from(raw);
      final senderId = (m['sender_id'] ?? m['senderId'] ?? m['from'] ?? '').toString();

      final sender = (senderId == currentUser.id)
          ? currentUser
          : User.fromJson(Map<String, dynamic>.from(m['sender'] ?? m['from_user'] ?? {}));

      final receiver = sender.id == currentUser.id
          ? User.fromJson(Map<String, dynamic>.from(m['receiver'] ?? m['to_user'] ?? {}))
          : currentUser;

      return Message.fromJson(
        json: m,
        sender: sender,
        receiver: receiver,
      );
    }).toList();
  }

  static Future<void> deleteMessage(String chatId, String messageId) async {
    final token = await _requireToken();
    
    // Endpoint confirmado por el usuario
    final uri = _buildUri('/chats/messages/$messageId');
    
    print('DEBUG: Intentando eliminar mensaje en: $uri');
    final res = await http.delete(uri, headers: _headers(token)).timeout(_timeout);
    
    if (res.statusCode == 200 || res.statusCode == 204) {
      print('DEBUG: Mensaje eliminado con éxito');
      return;
    }
    
    // Manejo de errores específicos del backend
    final body = res.body;
    if (body.contains('DELETE_TIME_EXPIRED')) {
      throw Exception('El tiempo para eliminar este mensaje (5 min) ha expirado.');
    }
    
    throw Exception('Error al eliminar mensaje (${res.statusCode}): $body');
  }
}
