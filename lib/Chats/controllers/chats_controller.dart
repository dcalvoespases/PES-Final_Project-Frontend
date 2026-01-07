import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../entities/chat.dart';
import '../entities/user.dart';
import '../services/chat_service.dart';
import '../socket_io_client/socket_io_client.dart';
import '../../core/utils/snackbar_service.dart';
import '../../core/network/api_config.dart';
import '../../core/services/offline_sync_service.dart';
import '../chat_settings.dart';

class ChatsController extends ChangeNotifier {
  User? currentUser;
  List<Chat> chats = [];
  bool isLoading = false;
  String? error;
  Timer? _refreshTimer;

  final SocketIOClient _socket = SocketIOClient();

  ChatsController({this.currentUser}) {
    if (currentUser != null) {
      _initSocket();
      loadChats();
      _startRefreshTimer();
    }
  }

  void updateCurrentUser(User? user) {
    currentUser = user;
    if (currentUser != null) {
      _initSocket();
      loadChats();
      _startRefreshTimer();
    } else {
      _socket.disconnect();
      _refreshTimer?.cancel();
      chats = [];
      notifyListeners();
    }
  }

  void _startRefreshTimer() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (currentUser != null && !isLoading) {
        loadChats(silent: true);
      }
    });
  }

  void _initSocket() async {
    try {
      await _socket.connect(ApiConfig.socketUrl);
      _socket.addMessageListener(_onNewMessage);
      
      // Listeners para nuevos chats
      _socket.on('new_chat', (data) => _onNewChat(data));
      _socket.on('chat_created', (data) => _onNewChat(data));
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  void _onNewChat(dynamic data) {
    if (currentUser == null) return;
    try {
      final chatJson = data is Map ? data : (data['chat'] ?? data);
      final newChat = Chat.fromJson(Map<String, dynamic>.from(chatJson), currentUser!);
      addChat(newChat);
    } catch (e) {
      print('Error al procesar nuevo chat vía socket: $e');
    }
  }

  void _onNewMessage(Map<String, dynamic> payload) {
    // Manejar evento de lectura global
    if (payload['type'] == 'messages_read') {
      final chatId = payload['chat_id'];
      final chatIndex = chats.indexWhere((c) => c.id == chatId);
      if (chatIndex != -1) {
        chats[chatIndex].unreadCount = 0;
        notifyListeners();
      }
      return;
    }

    final chatId = payload['chat_id'];
    final msgJson = payload['message'] ?? payload;
    final senderId = msgJson['sender_id'] ?? msgJson['senderId'];

    // 1. Actualizar lista de chats
    final chatIndex = chats.indexWhere((c) => c.id == chatId);
    if (chatIndex != -1) {
      final chat = chats[chatIndex];
      
      // Solo incrementar unread si no es nuestro mensaje y no estamos en ese chat
      if (senderId != currentUser?.id && ChatService.activeChatId != chatId) {
        chat.unreadCount += 1;
        
        // 2. Notificación in-app si no estamos en el chat
        _showInAppNotification(chat, msgJson['content'] ?? msgJson['text'] ?? '');
      }

      chat.lastMessagePreview = msgJson['content'] ?? msgJson['text'] ?? '';
      chat.updatedAt = DateTime.tryParse((msgJson['created_at'] ?? msgJson['createdAt'] ?? '').toString()) ?? DateTime.now();
      
      // Mover al principio
      chats.removeAt(chatIndex);
      chats.insert(0, chat);
      
      notifyListeners();
    } else {
      // Si el chat no existe en la lista, recargar
      loadChats();
    }
  }

  void _showInAppNotification(Chat chat, String message) {
    if (ChatSettings.soundEnabled) {
      SnackbarService.playNotificationSound();
    }
    if (ChatSettings.vibrationEnabled) {
      HapticFeedback.vibrate();
    }

    SnackbarService.showNotification(
      title: chat.other.name ?? chat.other.username,
      message: message,
      onTap: () {
        // La navegación se maneja externamente o mediante un callback si fuera necesario
        print('Tap en notificación de chat: ${chat.id}');
      },
    );
  }

  Future<void> loadChats({bool silent = false}) async {
    if (currentUser == null) return;
    if (!silent) {
      isLoading = true;
      error = null;
      notifyListeners();
    }

    try {
      final fetchedChats = await ChatService.getChats(currentUser!);
      
      // Merge inteligente: preservar chats que ya tenemos si tienen mensajes cargados
      if (chats.isEmpty) {
        chats = fetchedChats;
      } else {
        for (var newChat in fetchedChats) {
          final index = chats.indexWhere((c) => c.id == newChat.id);
          if (index != -1) {
            // Actualizar info básica pero mantener mensajes si los hay
            final existingMessages = chats[index].messages;
            chats[index] = newChat;
            if (existingMessages.isNotEmpty) {
              chats[index].messages = existingMessages;
            }
          } else {
            chats.add(newChat);
          }
        }
        // Ordenar por fecha de actualización
        chats.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      }
      
      // Guardar en caché offline
      await OfflineSyncService.saveChatsToCache(fetchedChats);
      error = null;
    } catch (e) {
      print('Error al cargar chats: $e');
      if (!silent) {
        error = e.toString();
        // Intentar cargar de caché offline si falla la red
        final cached = await OfflineSyncService.getCachedChats(currentUser!);
        if (cached.isNotEmpty) {
          chats = cached;
          error = null; // No mostrar error si tenemos caché
        }
      }
    } finally {
      if (!silent) {
        isLoading = false;
      }
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _socket.removeMessageListener(_onNewMessage);
    super.dispose();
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
