// message.dart
import 'user.dart';

enum MessageStatus { sending, sent, delivered, read }

class Message {
  final String id;
  final User sender;
  final User receiver;
  final String text;
  final List<String> mediaUrls;
  final DateTime timestamp;
  MessageStatus status;

  Message({
    required this.id,
    required this.sender,
    required this.receiver,
    required this.text,
    this.mediaUrls = const [],
    required this.timestamp,
    this.status = MessageStatus.sending,
  });

  /// fromJson con parámetros nombrados sender y receiver
  factory Message.fromJson({
    required Map<String, dynamic> json,
    required User sender,
    required User receiver,
  }) {
    return Message(
      id: json['message_id'] ?? '',
      sender: sender,
      receiver: receiver,
      text: json['content'] ?? '',
      mediaUrls: (json['media'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      timestamp: DateTime.parse(json['created_at']),
      status: MessageStatus.sent,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message_id': id,
      'sender_id': sender.id,
      'receiver_id': receiver.id,
      'content': text,
      'media': mediaUrls,
      'created_at': timestamp.toIso8601String(),
    };
  }
}
