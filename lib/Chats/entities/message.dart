// message.dart
import 'user.dart';

enum MessageStatus { pending, sending, sent, delivered, read, failed }

class Message {
  final String id;
  final User sender;
  final User receiver;
  final String text;
  final List<String> mediaUrls;
  final DateTime timestamp;
  MessageStatus status;
  final bool isDeleted;

  Message({
    required this.id,
    required this.sender,
    required this.receiver,
    required this.text,
    required this.timestamp,
    this.mediaUrls = const [],
    this.status = MessageStatus.pending,
    this.isDeleted = false,
  });

  factory Message.fromJson({
    required Map<String, dynamic> json,
    required User sender,
    required User receiver,
  }) {
    final statusStr = (json['status'] ?? '').toString().toUpperCase();
    MessageStatus status = MessageStatus.sent;
    final bool isDeleted = (json['is_deleted'] == true || json['isDeleted'] == true);

    if (statusStr == 'PENDING') status = MessageStatus.pending;
    if (statusStr == 'SENDING') status = MessageStatus.sending;
    if (statusStr == 'DELIVERED') status = MessageStatus.delivered;
    if (statusStr == 'READ' || json['is_read'] == true || json['read'] == true) status = MessageStatus.read;
    if (statusStr == 'FAILED') status = MessageStatus.failed;

    return Message(
      id: (json['message_id'] ?? json['id'] ?? json['_id'] ?? '').toString(),
      sender: sender,
      receiver: receiver,
      text: isDeleted ? 'Mensaje eliminado' : (json['content'] ?? json['text'] ?? '').toString(),
      mediaUrls: (json['media'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      timestamp: DateTime.tryParse((json['created_at'] ?? json['createdAt'] ?? json['timestamp'] ?? '').toString()) ??
          DateTime.now(),
      status: status,
      isDeleted: isDeleted,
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
