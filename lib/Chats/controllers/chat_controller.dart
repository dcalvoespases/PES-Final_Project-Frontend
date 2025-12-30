// chat_controller.dart
import 'package:flutter/material.dart';
import '../entities/chat.dart';
import '../entities/message.dart';
import '../entities/user.dart';
import '../services/chat_service.dart';
import '../socket_io_client/socket_io_client.dart';

class ChatController extends ChangeNotifier {
  final Chat chat;
  final User currentUser;
  List<Message> messages = [];
  bool isLoading = false;
  String? error;

  final SocketIOClient _socket = SocketIOClient();

  ChatController({required this.chat, required this.currentUser}) {
    _initSocket();
    loadMessages();
  }

  /// Inicializar socket y escuchar mensajes de este chat
  void _initSocket() async {
    try {
      await _socket.connect(ChatService.baseUrl);
      _socket.addMessageListener((payload) {
        if (payload['chat_id'] != chat.id) return;

        final msgJson = payload['message'];
        final sender = msgJson['sender_id'] == currentUser.id ? currentUser : chat.other;
        final receiver = sender.id == currentUser.id ? chat.other : currentUser;
        final message = chat.createMessageFromJson(msgJson, sender, receiver);

        messages.add(message);
        notifyListeners();

        _socket.emitMessageReceived(message.id);
      });
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  /// Cargar mensajes de este chat
  Future<void> loadMessages({int limit = 50}) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      messages = await ChatService.getMessages(chat.id, currentUser, limit: limit);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Enviar mensaje
  Future<void> sendMessage(String text, {List<String>? media}) async {
    try {
      final message = await ChatService.sendMessage(chat.id, text, currentUser, chat.other, media: media);
      messages.add(message);
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  /// Marcar todos los mensajes como leídos
  Future<void> markAsRead() async {
    try {
      await ChatService.markChatAsRead(chat.id);
      for (var m in messages) {
        if (m.receiver.id == currentUser.id) {
          m.status = MessageStatus.read;
        }
      }
      chat.unreadCount = 0;
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  /// Limpiar socket cuando se cierra el chat
  void disposeSocket() {
    _socket.removeMessageListener((payload) {});
  }
}
