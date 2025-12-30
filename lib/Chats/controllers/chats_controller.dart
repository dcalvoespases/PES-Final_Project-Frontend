// chats_controller.dart
import 'package:flutter/material.dart';
import '../entities/chat.dart';
import '../entities/user.dart';
import '../services/chat_service.dart';
import '../socket_io_client/socket_io_client.dart';

class ChatsController extends ChangeNotifier {
  final User currentUser;
  List<Chat> chats = [];
  bool isLoading = false;
  String? error;

  final SocketIOClient _socket = SocketIOClient();

  ChatsController({required this.currentUser}) {
    _initSocket();
    loadChats();
  }

  /// Inicializar socket y listeners de mensajes globales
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

  /// Cargar chats del backend
  Future<void> loadChats() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      chats = await ChatService.getChats(currentUser);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Limpiar socket al cerrar sesión
  void disposeSocket() {
    _socket.disconnect();
  }
}
