// chats_controller.dart
import 'package:collection/collection.dart'; // Para firstWhereOrNull
import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

import 'chat.dart';
import 'chat_service.dart';
import 'message.dart';
import 'user.dart';

class ChatsController extends ChangeNotifier {
  final User currentUser;
  List<Chat> chats = [];
  late IO.Socket socket;

  ChatsController({required this.currentUser}) {
    initSocket();
    loadChats();
  }

  /// Inicializar Socket.IO
  void initSocket() {
    socket = IO.io(
      'https://tu-api.com',
      <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': true,
        'auth': {'token': 'TU_JWT_AQUI'},
      },
    );

    socket.onConnect((_) {
      print('🔌 Socket conectado');
    });

    socket.onDisconnect((_) {
      print('🔌 Socket desconectado');
    });

    // Escuchar nuevos mensajes
    socket.on('new_message', (payload) {
      final chatId = payload['chat_id'];
      final msgJson = payload['message'];
      final chat = chats.firstWhereOrNull((c) => c.id == chatId);

      if (chat != null) {
        final sender = (msgJson['sender_id'] == currentUser.id) ? currentUser : chat.other;
        final receiver = (msgJson['sender_id'] == currentUser.id) ? chat.other : currentUser;
        final message = Message.fromJson(json: msgJson, sender: sender, receiver: receiver);

        chat.addMessage(message);
        notifyListeners();

        // Confirmar recepción
        socket.emit('message_received', {'message_id': message.id});
      }
    });
  }

  /// Cargar lista de chats desde backend
  Future<void> loadChats() async {
    try {
      final list = await ChatService.getChats(currentUser);
      chats = list;
      notifyListeners();
    } catch (e) {
      print('Error al cargar chats: $e');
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
