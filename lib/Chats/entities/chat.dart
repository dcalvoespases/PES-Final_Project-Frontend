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
    // Buscar el "otro" usuario en diferentes posibles campos del backend
    Map<String, dynamic> otherJson = {};
    
    if (json['other_user'] != null) {
      otherJson = Map<String, dynamic>.from(json['other_user']);
    } else if (json['participant'] != null) {
      otherJson = Map<String, dynamic>.from(json['participant']);
    } else if (json['user1'] != null && json['user1']['id'] != currentUser.id) {
      otherJson = Map<String, dynamic>.from(json['user1']);
    } else if (json['user2'] != null && json['user2']['id'] != currentUser.id) {
      otherJson = Map<String, dynamic>.from(json['user2']);
    } else if (json['participants'] is List) {
      final participants = json['participants'] as List;
      final other = participants.firstWhere(
        (p) => p['id'] != currentUser.id && p['uid'] != currentUser.id,
        orElse: () => participants.isNotEmpty ? participants.first : {},
      );
      otherJson = Map<String, dynamic>.from(other);
    }

    // Mapear name + surname si existen
    String? fullName;
    if (otherJson['name'] != null || otherJson['surname'] != null) {
      fullName = '${otherJson['name'] ?? ''} ${otherJson['surname'] ?? ''}'.trim();
    }

    final otherUser = User(
      id: (otherJson['uid'] ?? otherJson['id'] ?? otherJson['_id'] ?? '').toString(),
      username: (otherJson['username'] ?? '').toString(),
      name: fullName ?? otherJson['name']?.toString(),
      avatarUrl: (otherJson['profile_picture'] ?? otherJson['avatar'] ?? otherJson['avatar_url'])?.toString(),
    );

    final lastMsgJson = json['last_message'] is Map ? json['last_message'] : (json['lastMessage'] is Map ? json['lastMessage'] : {});
    final lastMessagePreview = lastMsgJson.isNotEmpty 
        ? (lastMsgJson['content'] ?? lastMsgJson['text'] ?? '').toString()
        : (json['last_message'] ?? json['lastMessage'] ?? '').toString();

    return Chat(
      id: (json['chat_id'] ?? json['id'] ?? json['_id'] ?? '').toString(),
      other: otherUser,
      messages: [],
      lastMessagePreview: lastMessagePreview,
      updatedAt: DateTime.tryParse((json['updated_at'] ?? json['updatedAt'] ?? json['timestamp'] ?? json['created_at'] ?? '').toString()) ??
          DateTime.now(),
      unreadCount: json['unread_count'] ?? json['unreadCount'] ?? 0,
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

  Map<String, dynamic> toJson() => {
        'chat_id': id,
        'other_user': other.toJson(),
        'last_message': lastMessagePreview,
        'updated_at': updatedAt.toIso8601String(),
        'unread_count': unreadCount,
      };
}
