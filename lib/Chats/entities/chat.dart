import 'message.dart';
import 'user.dart';

class Chat {
  final String id;
  final User other; // Otro usuario del chat
  List<Message> messages; // Lista de mensajes
  String lastMessagePreview; // Texto del último mensaje
  DateTime updatedAt; // Última actualización del chat
  int unreadCount; // Mensajes no leídos


  Chat({
    required this.id,
    required this.other,
    this.messages = const [],
    this.lastMessagePreview = '',
    DateTime? updatedAt,
    this.unreadCount = 0,
  }) : updatedAt = updatedAt ?? DateTime.now();

  bool get isEmpty => messages.isEmpty;

  /// Crear Chat desde JSON del endpoint /api/chats
  factory Chat.fromJson(Map<String, dynamic> json, User currentUser) {
    final otherUserJson = json['other_user'] ?? {};
    final otherUser = User(
      id: otherUserJson['uid'] ?? '', 
      username: otherUserJson['username'] ?? '',
      name: otherUserJson['name'],
      email: otherUserJson['email'],
      avatarUrl: otherUserJson['profile_picture'],
    );

    final lastMsgJson = json['last_message'] ?? {};
    final lastMessagePreview = lastMsgJson['content'] ?? '';

    return Chat(
      id: json['chat_id'] ?? '',
      other: otherUser,
      messages: [],
      lastMessagePreview: lastMessagePreview,
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
      unreadCount: json['unread_count'] ?? 0,
    );
  }

  /// Crear un Message a partir de JSON (para usar en ChatController)
  Message createMessageFromJson(Map<String, dynamic> json, User sender, User receiver) {
    return Message.fromJson(
      json: {
        'message_id': json['message_id'] ?? '',
        'content': json['content'] ?? '',
        'media': json['media'] ?? [],
        'created_at': json['created_at'] ?? DateTime.now().toIso8601String(),
      },
      sender: sender,
      receiver: receiver,
    );
  }

  /// Añadir mensaje al chat
  void addMessage(Message message) {
    messages.add(message);
    lastMessagePreview = message.text;
    updatedAt = message.timestamp;
    if (message.receiver.id == other.id) {
      unreadCount += 1;
    }
  }

  /// Marcar todos los mensajes como leídos
  void markAllAsRead() {
    for (var msg in messages) {
      if (msg.receiver.id == other.id) {
        msg.status = MessageStatus.read;
      }
    }
    unreadCount = 0;
  }

  static Chat empty() {
    return Chat(
      id: '',
      other: User(id: '', username: ''),
      messages: [],
      lastMessagePreview: '',
      updatedAt: DateTime.now(),
      unreadCount: 0,
    );
  }
}
