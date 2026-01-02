import 'package:flutter/material.dart';
import '../entities/chat.dart';
import '../entities/message.dart';
import '../entities/user.dart';
import '../services/chat_service.dart';
import '../socket_io_client/socket_io_client.dart';

class ChatController extends ChangeNotifier {
  final Chat chat;
  final User currentUser;
  List<Message> messages = [];
  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;
  String? error;

  final SocketIOClient _socket = SocketIOClient();

  ChatController({required this.chat, required this.currentUser}) {
    _initSocket();
    loadMessages();
  }

  void _initSocket() async {
    try {
      await _socket.connect(ChatService.baseUrl);
      _socket.addMessageListener(_onNewMessage);
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  void _onNewMessage(Map<String, dynamic> payload) {
    if (payload['chat_id'] != chat.id) return;

    final msgJson = payload['message'];
    final sender = msgJson['sender_id'] == currentUser.id ? currentUser : chat.other;
    final receiver = sender.id == currentUser.id ? chat.other : currentUser;
    final message = chat.createMessageFromJson(msgJson, sender, receiver);

    messages.add(message);
    notifyListeners();

    _socket.emitMessageReceived(message.id);
  }

  Future<void> loadMessages({int limit = 50}) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      messages = await ChatService.getMessages(chat.id, currentUser, limit: limit);
      hasMore = messages.length >= limit;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreMessages({int limit = 50}) async {
    if (isLoadingMore || !hasMore) return;
    isLoadingMore = true;
    notifyListeners();

    try {
      final moreMessages = await ChatService.getMessages(
        chat.id,
        currentUser,
        limit: limit,
        // offset: messages.length, // If backend supports offset
      );
      if (moreMessages.isEmpty) {
        hasMore = false;
      } else {
        messages.insertAll(0, moreMessages);
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> sendMessage(String text, {List<String>? media}) async {
    try {
      final message = await ChatService.sendMessage(chat.id, text, currentUser, chat.other, media: media);
      messages.add(message);
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  Future<void> markAsRead() async {
    try {
      await ChatService.markChatAsRead(chat.id);
      for (var m in messages) {
        if (m.receiver.id == currentUser.id) {
          m.status = MessageStatus.read;
        }
      }
      chat.unreadCount = 0;
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  void disposeSocket() {
    _socket.removeMessageListener(_onNewMessage);
  }
}
