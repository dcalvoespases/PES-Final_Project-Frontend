// chat.dart
import 'message.dart';
import 'user.dart';

class Chat {
  final String id;
  final User other; 
  List<Message> messages;
  String lastMessagePreview;
  DateTime updatedAt;
  int unreadCount;

  Chat({
    required this.id,
    required this.other,
    List<Message>? messages,
    this.lastMessagePreview = '',
    DateTime? updatedAt,
    this.unreadCount = 0,
  })  : messages = messages ?? [],
        updatedAt = updatedAt ?? DateTime.now();

  bool get isEmpty => id.isEmpty;

  factory Chat.empty() {
    return Chat(
      id: '',
      other: User(id: '', username: ''),
    );
  }

  factory Chat.fromJson(Map<String, dynamic> json, User currentUser) {
    final otherJson = json['other_user'] ?? {};
    final otherUser = User(
      id: otherJson['uid']?.toString() ?? '',
      username: otherJson['username']?.toString() ?? '',
      name: otherJson['name']?.toString(),
      email: otherJson['email']?.toString(),
      avatarUrl: otherJson['profile_picture']?.toString(),
    );

    final lastMsgJson = json['last_message'] ?? {};
    final lastMessagePreview = lastMsgJson['content']?.toString() ?? '';

    return Chat(
      id: json['chat_id']?.toString() ?? '',
      other: otherUser,
      messages: [],
      lastMessagePreview: lastMessagePreview,
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
          DateTime.now(),
      unreadCount: json['unread_count'] ?? 0,
    );
  }

  Message createMessageFromJson(
      Map<String, dynamic> json, User sender, User receiver) {
    return Message.fromJson(json: json, sender: sender, receiver: receiver);
  }

  void addMessage(Message message) {
    messages.add(message);
    lastMessagePreview = message.text;
    updatedAt = message.timestamp;
    if (message.receiver.id == other.id) unreadCount += 1;
  }

  void markAllAsRead() {
    for (var m in messages) {
      if (m.receiver.id == other.id) m.status = MessageStatus.read;
    }
    unreadCount = 0;
  }
}
