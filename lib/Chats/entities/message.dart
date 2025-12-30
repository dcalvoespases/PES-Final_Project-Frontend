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
    required this.timestamp,
    this.mediaUrls = const [],
    this.status = MessageStatus.sending,
  });

  factory Message.fromJson({
    required Map<String, dynamic> json,
    required User sender,
    required User receiver,
  }) {
    return Message(
      id: json['message_id']?.toString() ?? '',
      sender: sender,
      receiver: receiver,
      text: json['content']?.toString() ?? '',
      mediaUrls: (json['media'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      timestamp: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      status: json['is_read'] == true
          ? MessageStatus.read
          : (json['delivered'] == true
              ? MessageStatus.delivered
              : MessageStatus.sent),
    );
  }

  Map<String, dynamic> toJson() => {
        'message_id': id,
        'sender_id': sender.id,
        'receiver_id': receiver.id,
        'content': text,
        'media': mediaUrls,
        'created_at': timestamp.toIso8601String(),
      };
}
