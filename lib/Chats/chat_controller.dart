// chat_controller.dart
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../core/services/offline_sync_service.dart';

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

  @override
  void dispose() {
    ChatService.removeListener(_onNewMessage);
    super.dispose();
  }

  /// Cargar historial de mensajes desde backend
  Future<void> loadMessages({int limit = 50}) async {
    try {
      final messages = await ChatService.fetchMessages(chat.id, currentUser.id, limit: limit);
      chat.messages = messages;
      notifyListeners();
    } catch (e) {
      // Error silenciado
    }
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

    // Verificar conectividad
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.none)) {
      // Guardar en cola local si no hay conexión
      await OfflineSyncService.queueMessage(
        chatId: chat.id,
        content: text,
        senderId: currentUser.id,
        receiverId: chat.other.id,
        media: mediaUrls,
      );
      return;
    }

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
      // Si falla el envío por red, guardar en cola local
      await OfflineSyncService.queueMessage(
        chatId: chat.id,
        content: text,
        senderId: currentUser.id,
        receiverId: chat.other.id,
        media: mediaUrls,
      );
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
    ChatService.onNewMessage(_onNewMessage);
  }

  void _onNewMessage(Map<String, dynamic> payload) {
    // Solo procesar si el mensaje pertenece a este chat
    if (payload['chat_id'] != chat.id) return;

    final msgJson = payload['message'] ?? payload; // Depende de la estructura del backend

    // Determinar sender y receiver usando chat.me y chat.other
    final sender = msgJson['sender_id'] == currentUser.id ? currentUser : chat.other;
    final receiver = sender.id == currentUser.id ? chat.other : currentUser;

    final msg = Message.fromJson(
      json: msgJson,
      sender: sender,
      receiver: receiver,
    );

    // Evitar duplicados si ya lo añadimos localmente al enviar
    if (chat.messages.any((m) => m.id == msg.id)) return;

    chat.addMessage(msg);
    notifyListeners();
  }
}
