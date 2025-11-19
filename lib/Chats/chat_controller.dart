import 'package:flutter/foundation.dart';
import 'chat_screen.dart';
import 'message.dart';
import 'chat.dart';

/// Controller para manejar un chat 1:1 entre dos usuarios
class ChatDetailController extends ChangeNotifier {
  final Chat chat;

  ChatDetailController({required this.chat});

  /// Mensajes del chat ordenados por timestamp
  List<Message> get messages {
    final sorted = List<Message>.from(chat.messages);
    sorted.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return sorted;
  }

  /// Carga los mensajes desde backend (placeholder)
  Future<void> loadMessages() async {
    // TODO: Reemplazar por llamada real al backend
    await chat.loadMessages();

    // Ordenar por fecha (por si backend devuelve desordenados)
    chat.messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    notifyListeners();
  }

  /// Envía un mensaje
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Crear mensaje local
    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: chat.myUserId,
      receiverId: chat.otherUserId,
      text: text,
      timestamp: DateTime.now(),
    );

    // Añadir a la lista local de mensajes
    chat.messages.add(message);
    notifyListeners();

    // TODO: Enviar mensaje al backend
    // await Api.sendMessage(chat.id, message);
  }

  /// Marca todos los mensajes del otro usuario como leídos
  Future<void> markAllAsRead() async {
    for (var msg in chat.messages) {
      if (msg.senderId == chat.otherUserId && !msg.isRead) {
        msg.isRead = true;

        // TODO: Notificar backend que se leyó el mensaje
        // await Api.markMessageAsRead(msg.id);
      }
    }
    notifyListeners();
  }

  /// Agrega un mensaje recibido desde backend en tiempo real
  void receiveMessage(Message message) {
    chat.messages.add(message);
    notifyListeners();
  }

  /// Borra un mensaje (opcional)
  Future<void> deleteMessage(String messageId) async {
    chat.messages.removeWhere((msg) => msg.id == messageId);

    // TODO: Llamada al backend para borrar
    // await Api.deleteMessage(messageId);

    notifyListeners();
  }

  /// Vacía la lista de mensajes (por ejemplo al salir del chat)
  void clearMessages() {
    chat.messages.clear();
    notifyListeners();
  }
}
