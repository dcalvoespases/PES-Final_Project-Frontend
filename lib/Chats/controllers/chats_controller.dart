import 'package:flutter/material.dart';
import '../entities/chat.dart';
import '../entities/user.dart';
import '../services/chat_service.dart';
import '../socket_io_client/socket_io_client.dart';

class ChatsController extends ChangeNotifier {
  User? currentUser;
  List<Chat> chats = [];
  bool isLoading = false;
  String? error;

  final SocketIOClient _socket = SocketIOClient();

  ChatsController({this.currentUser}) {
    if (currentUser != null) {
      _initSocket();
      loadChats();
    }
  }

  void updateCurrentUser(User? user) {
    currentUser = user;
    if (currentUser != null) {
      _initSocket();
      loadChats();
    } else {
      _socket.disconnect();
      chats = [];
      notifyListeners();
    }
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
    final chatId = payload['chat_id'];
    final chat = chats.firstWhere((c) => c.id == chatId, orElse: () => Chat.empty());
    if (!chat.isEmpty) {
      chat.unreadCount += 1;
      chat.lastMessagePreview = payload['message']['content'] ?? '';
      chat.updatedAt = DateTime.tryParse(payload['message']['created_at'] ?? '') ?? DateTime.now();
      notifyListeners();
    }
  }

  Future<void> loadChats() async {
    if (currentUser == null) return;
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      chats = await ChatService.getChats(currentUser!);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void disposeSocket() {
    _socket.removeMessageListener(_onNewMessage);
  }

  Chat? getChatById(String id) {
    try {
      return chats.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  void addChat(Chat chat) {
    if (getChatById(chat.id) == null) {
      chats.insert(0, chat);
      notifyListeners();
    }
  }
}
