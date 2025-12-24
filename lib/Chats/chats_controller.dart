// chats_controller.dart
import 'package:collection/collection.dart'; // Para firstWhereOrNull
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Para HapticFeedback
import 'package:connectivity_plus/connectivity_plus.dart';

import '../core/utils/snackbar_service.dart';
import 'chat.dart';
import 'chat_service.dart';
import 'message.dart';
import 'user.dart';

class ChatsController extends ChangeNotifier {
  User? currentUser;
  List<Chat> chats = [];

  ChatsController({this.currentUser}) {
    if (currentUser != null) {
      _setupSocketListener();
      _setupConnectivityListener();
      loadChats();
    }
  }

  void updateCurrentUser(User user) {
    if (currentUser?.id == user.id) return;
    currentUser = user;
    _setupSocketListener();
    _setupConnectivityListener();
    loadChats();
    notifyListeners();
  }

  void _setupConnectivityListener() {
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      if (results.any((r) => r != ConnectivityResult.none)) {
        loadChats();
      }
    });
  }

  void _setupSocketListener() {
    if (currentUser == null) return;
    
    // Listener para nuevos mensajes
    ChatService.onNewMessage((payload) {
      final chatId = payload['chat_id'];
      final msgJson = payload['message'] ?? payload;
      final chat = chats.firstWhereOrNull((c) => c.id == chatId);

      if (chat != null) {
        final sender = (msgJson['sender_id'] == currentUser!.id) ? currentUser! : chat.other;
        final receiver = (msgJson['sender_id'] == currentUser!.id) ? chat.other : currentUser!;
        final message = Message.fromJson(json: msgJson, sender: sender, receiver: receiver);

        chat.addMessage(message);
        
        // Mover el chat al principio de la lista
        chats.remove(chat);
        chats.insert(0, chat);
        
        notifyListeners();

        // Feedback táctil y sonoro
        if (message.sender.id != currentUser!.id) {
          HapticFeedback.vibrate();
          SnackbarService.playNotificationSound();

          // Mostrar notificación si no estamos en ese chat
          if (ChatService.activeChatId != chat.id) {
            SnackbarService.showNotification(
              title: chat.other.name ?? chat.other.username,
              message: message.text,
            );
          }
        }
      } else {
        // Si el chat no existe en la lista local, recargar chats
        loadChats();
      }
    });

    // Listener para mensajes leídos
    ChatService.onEvent('messages_read', (data) {
      final chatId = data['chat_id'];
      final chat = chats.firstWhereOrNull((c) => c.id == chatId);
      if (chat != null) {
        chat.markAsRead();
        notifyListeners();
      }
    });

    // Listener para mensajes entregados
    ChatService.onEvent('message_delivered', (data) {
      final chatId = data['chat_id'];
      final messageId = data['message_id'];
      final chat = chats.firstWhereOrNull((c) => c.id == chatId);
      if (chat != null) {
        final msg = chat.messages.firstWhereOrNull((m) => m.id == messageId);
        if (msg != null && msg.status.index < MessageStatus.delivered.index) {
          msg.status = MessageStatus.delivered;
          notifyListeners();
        }
      }
    });
  }

  @override
  void dispose() {
    // Es importante limpiar el listener si el controlador se destruye
    // Aunque si es global, no se destruirá hasta que se cierre la app
    super.dispose();
  }

  /// Cargar lista de chats desde backend
  Future<void> loadChats() async {
    if (currentUser == null) return;
    try {
      final list = await ChatService.getChats(currentUser!);
      chats = list;
      notifyListeners();
    } catch (e) {
      // Error silenciado o manejado por UI
    }
  }

  /// Añadir nuevo chat manualmente
  void addChat(Chat chat) {
    chats.insert(0, chat);
    notifyListeners();
  }

  /// Actualizar chat existente
  void updateChat(Chat chat) {
    final index = chats.indexWhere((c) => c.id == chat.id);
    if (index != -1) {
      chats[index] = chat;
      notifyListeners();
    }
  }

  /// Obtener chat por ID
  Chat? getChatById(String id) {
    return chats.firstWhereOrNull((c) => c.id == id);
  }
}
