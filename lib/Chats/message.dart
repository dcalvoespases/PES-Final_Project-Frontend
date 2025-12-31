// message.dart
import 'user.dart';

enum MessageStatus { pending, sent, delivered, read, failed }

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
    required this.timestamp, this.mediaUrls = const [],
    this.status = MessageStatus.pending,
  });

  /// fromJson con parámetros nombrados sender y receiver
  factory Message.fromJson({
    required Map<String, dynamic> json,
    required User sender,
    required User receiver,
  }) {
    final statusStr = (json['status'] ?? '').toString().toLowerCase();
    MessageStatus status;
    switch (statusStr) {
      case 'sent':
        status = MessageStatus.sent;
        break;
      case 'delivered':
        status = MessageStatus.delivered;
        break;
      case 'read':
        status = MessageStatus.read;
        break;
      case 'failed':
        status = MessageStatus.failed;
        break;
      default:
        status = (json['is_read'] == true) ? MessageStatus.read : MessageStatus.pending;
    }

    return Message(
      id: (json['message_id'] ?? json['id'] ?? json['_id'] ?? '').toString(),
      sender: sender,
      receiver: receiver,
      text: (json['content'] ?? json['text'] ?? '').toString(),
      mediaUrls: (json['media'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      timestamp: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : (json['timestamp'] != null ? DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now() : DateTime.now()),
      status: status,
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
