// chat.dart
import 'message.dart';
import 'user.dart';

class Chat {
  final String id;
  final User me;
  final User other;
  List<Message> messages;
  String? lastMessage;
  DateTime? updatedAt;
  int unreadCount;

  Chat({
    required this.id,
    required this.me,
    required this.other,
    this.messages = const [],
    this.lastMessage,
    this.updatedAt,
    this.unreadCount = 0,
  });

  factory Chat.fromJson(Map<String, dynamic> json, User currentUser) {
    final user1 = User.fromJson(json['user1']);
    final user2 = User.fromJson(json['user2']);
    final otherUser = (user1.id == currentUser.id) ? user2 : user1;

    return Chat(
      id: json['id'] ?? '',
      me: currentUser,
      other: otherUser,
      messages: (json['messages'] as List<dynamic>? ?? [])
        .map((m) => Message.fromJson(
              json: m,
              sender: (m['sender_id'] == currentUser.id) ? currentUser : otherUser,
              receiver: (m['sender_id'] == currentUser.id) ? otherUser : currentUser,
            ))
        .toList(),
      lastMessage: json['lastMessage'],
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      unreadCount: json['unread_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user1': me.toJson(),
      'user2': other.toJson(),
      'messages': messages.map((m) => m.toJson()).toList(),
    };
  }

  /// Añadir mensaje nuevo (real del usuario o recibido por socket)
  void addMessage(Message message) {
    messages.add(message);
    lastMessage = message.text;
    updatedAt = message.timestamp;
    if (message.sender.id != me.id) unreadCount++;
  }

  /// Marcar todos los mensajes como leídos
  void markAsRead() {
    unreadCount = 0;
    for (final msg in messages) {
      if (msg.status.index < MessageStatus.read.index) {
        msg.status = MessageStatus.read;
      }
    }
  }
}
