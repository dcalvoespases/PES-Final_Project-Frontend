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
    // Soporte para Swagger: chat_id, other_user, last_message, unread_count, updated_at
    final String id = (json['chat_id'] ?? json['id'] ?? json['_id'] ?? '').toString();
    
    final otherUserData = json['other_user'] ?? json['user1'] ?? json['user_1'] ?? json['user2'] ?? json['user_2'];
    
    User otherUser;
    if (json['other_user'] != null) {
      final ou = json['other_user'];
      otherUser = User(
        id: (ou['uid'] ?? ou['id'] ?? '').toString(),
        username: (ou['username'] ?? '').toString(),
        name: (ou['name'] ?? '').toString(),
      );
    } else {
      final user1Data = json['user1'] ?? json['user_1'];
      final user2Data = json['user2'] ?? json['user_2'];
      final user1 = user1Data != null ? User.fromJson(user1Data) : User(id: '', username: 'Unknown');
      final user2 = user2Data != null ? User.fromJson(user2Data) : User(id: '', username: 'Unknown');
      otherUser = (user1.id == currentUser.id) ? user2 : user1;
    }

    String? lastMsg;
    if (json['last_message'] != null) {
      lastMsg = json['last_message']['content']?.toString();
    } else {
      lastMsg = (json['lastMessage'] ?? json['last_message_text'])?.toString();
    }

    return Chat(
      id: id,
      me: currentUser,
      other: otherUser,
      messages: (json['messages'] as List<dynamic>? ?? [])
        .map((m) => Message.fromJson(
              json: m,
              sender: (m['sender_id'] == currentUser.id) ? currentUser : otherUser,
              receiver: (m['sender_id'] == currentUser.id) ? otherUser : currentUser,
            ))
        .toList(),
      lastMessage: lastMsg,
      updatedAt: json['updated_at'] != null 
          ? DateTime.tryParse(json['updated_at'].toString()) 
          : (json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'].toString()) : null),
      unreadCount: int.tryParse((json['unread_count'] ?? json['unreadCount'] ?? 0).toString()) ?? 0,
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
