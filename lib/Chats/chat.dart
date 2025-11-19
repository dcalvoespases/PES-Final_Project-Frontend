// chat.dart
import 'message.dart';

/// Representa un chat 1:1 entre dos usuarios
class Chat {
  final String id;          // ID único del chat
  final String myUserId;    // Mi usuario
  final String otherUserId; // Usuario con el que hablo
  List<Message> messages;    // Lista de mensajes del chat

  Chat({
    required this.id,
    required this.myUserId,
    required this.otherUserId,
    this.messages = const [],
  });

  /// Crear Chat desde JSON (por ejemplo desde backend)
  factory Chat.fromJson(Map<String, dynamic> json, String currentUserId) {
    // Determinar quién es "otro usuario"
    String otherId = (json['user1Id'] == currentUserId)
        ? json['user2Id']
        : json['user1Id'];

    return Chat(
      id: json['id'] ?? '',
      myUserId: currentUserId,
      otherUserId: otherId,
      messages: (json['messages'] as List<dynamic>? ?? [])
          .map((msg) => Message.fromJson(msg))
          .toList(),
    );
  }

  /// Convertir Chat a JSON (para enviar al backend)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'myUserId': myUserId,
      'otherUserId': otherUserId,
      'messages': messages.map((msg) => msg.toJson()).toList(),
    };
  }

  /// Placeholder: cargar mensajes desde backend
  Future<void> loadMessages() async {
    // TODO: reemplazar con llamada real a backend
    messages = [
      Message(
        id: 'msg1',
        senderId: myUserId,
        receiverId: otherUserId,
        text: 'Hola, ¿cómo estás?',
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
      Message(
        id: 'msg2',
        senderId: otherUserId,
        receiverId: myUserId,
        text: '¡Bien! ¿Y tú?',
        timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
      ),
    ];
  }

  /// Placeholder: enviar mensaje
  Future<void> sendMessage(String text) async {
    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: myUserId,
      receiverId: otherUserId,
      text: text,
      timestamp: DateTime.now(),
    );

    // TODO: enviar mensaje al backend
    messages.add(message);
  }
}
