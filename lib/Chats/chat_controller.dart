// chat_controller.dart
import 'package:flutter/material.dart';

import 'chat.dart';
import 'chat_service.dart';
import 'message.dart';
import 'user.dart';

class ChatController extends ChangeNotifier {
  final Chat chat;
  final User currentUser;

  ChatController({required this.chat, required this.currentUser}) {
    loadMessages();
    setupSocketListener();
    markMessagesAsRead();
  }

  /// Cargar historial de mensajes desde backend
  Future<void> loadMessages({int limit = 50}) async {
    final messages = await ChatService.fetchMessages(chat.id, currentUser.id, limit: limit);
    chat.messages = messages;
    notifyListeners();
  }

  /// Enviar mensaje
  Future<void> sendMessage(String text, {List<String>? mediaUrls}) async {
    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: currentUser,
      receiver: chat.other,
      text: text,
      mediaUrls: mediaUrls ?? [],
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
    );

    chat.addMessage(message);
    notifyListeners();

    try {
      final sentMessage = await ChatService.sendMessage(
        chat.id,
        text,
        currentUser.id,
        chat.other.id,
        mediaUrls: mediaUrls,
      );

      // Reemplazar el mensaje temporal por el real del backend
      final index = chat.messages.indexWhere((m) => m.id == message.id);
      if (index != -1) chat.messages[index] = sentMessage;

      notifyListeners();
    } catch (e) {
      // Opcional: marcar mensaje como fallido
      message.status = MessageStatus.sending;
      notifyListeners();
    }
  }

  /// Marcar todos los mensajes como leídos
  Future<void> markMessagesAsRead() async {
    await ChatService.markChatAsRead(chat.id);
    chat.markAsRead();
    notifyListeners();
  }

  /// Escuchar mensajes entrantes en tiempo real
  void setupSocketListener() {
    ChatService.onNewMessage((payload) {
      // Determinar sender y receiver usando chat.me y chat.other
      final sender = payload['sender_id'] == currentUser.id ? currentUser : chat.other;
      final receiver = sender.id == currentUser.id ? chat.other : currentUser;

      final msg = Message.fromJson(
        json: payload,
        sender: sender,
        receiver: receiver,
      );

      chat.addMessage(msg);
      notifyListeners();
    });
  }
}
