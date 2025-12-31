// chats_controller.dart
import 'dart:async'; // Para Timer
import 'package:collection/collection.dart'; // Para firstWhereOrNull
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Para HapticFeedback
import 'package:connectivity_plus/connectivity_plus.dart';

import '../core/utils/snackbar_service.dart';
import '../core/services/offline_sync_service.dart';
import 'chat.dart';
import 'chat_service.dart';
import 'chat_settings.dart';
import 'message.dart';
import 'user.dart';

class ChatsController extends ChangeNotifier {
  User? currentUser;
  List<Chat> chats = [];
  Timer? _refreshTimer;

  ChatsController({this.currentUser}) {
    ChatSettings.load(); // Cargar configuración de notificaciones
    if (currentUser != null) {
      _setupSocketListener();
      _setupConnectivityListener();
      _startPeriodicRefresh();
      loadChats();
    }
  }

  bool _listenersInitialized = false;

  void updateCurrentUser(User user) {
    print('DEBUG: ChatsController.updateCurrentUser - Usuario: ${user.username} (ID: ${user.id})');
    if (currentUser?.id == user.id) {
      print('DEBUG: ChatsController.updateCurrentUser - El ID es el mismo, ignorando.');
      return;
    }
    currentUser = user;
    
    if (!_listenersInitialized) {
      _setupSocketListener();
      _setupConnectivityListener();
      _startPeriodicRefresh();
      _listenersInitialized = true;
    }
    
    loadChats();
    notifyListeners();
  }

  void _startPeriodicRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (currentUser != null) {
        print('DEBUG: Refresco periódico de chats...');
        loadChats();
      }
    });
  }

  void _setupConnectivityListener() {
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      if (results.any((r) => r != ConnectivityResult.none)) {
        print('DEBUG: Conexión restablecida, sincronizando...');
        loadChats();
        
        // Mostrar notificación de reconexión
        SnackbarService.showNotification(
          title: 'Conexión restablecida',
          message: 'Sincronizando tus mensajes...',
        );
      }
    });
  }

  void _setupSocketListener() {
    if (currentUser == null) return;
    
    // Listener para nuevos mensajes
    ChatService.onNewMessage((payload) {
      print('DEBUG: ChatsController recibiendo mensaje socket: $payload');
      final String? chatId = (payload['chat_id'] ?? payload['message']?['chat_id'])?.toString();
      final msgJson = payload['message'] ?? payload;
      
      if (chatId == null) {
        print('DEBUG: No se encontró chatId en el payload');
        return;
      }
      
      final chat = chats.firstWhereOrNull((c) => c.id == chatId);

      if (chat != null) {
        print('DEBUG: Chat encontrado en la lista, actualizando...');
        final senderId = (msgJson['sender_id'] ?? msgJson['sender']?['id'])?.toString();
        final sender = (senderId == currentUser!.id) ? currentUser! : chat.other;
        final receiver = (senderId == currentUser!.id) ? chat.other : currentUser!;
        final message = Message.fromJson(json: msgJson, sender: sender, receiver: receiver);

        // Evitar duplicados de forma robusta
        if (chat.messages.any((m) => m.id == message.id)) {
          print('DEBUG: Mensaje duplicado en ChatsController, ignorando.');
          return;
        }
        
        // Si el mensaje es mío, comprobar si hay uno en estado 'pending' con el mismo contenido
        if (sender.id == currentUser!.id) {
          final pendingMsg = chat.messages.firstWhereOrNull(
            (m) => m.status == MessageStatus.pending && m.text == message.text
          );
          if (pendingMsg != null) {
            print('DEBUG: ChatsController detectó mensaje propio vía socket, actualizando ID...');
            final idx = chat.messages.indexOf(pendingMsg);
            chat.messages[idx] = message;
            notifyListeners();
            return;
          }
        }

        chat.addMessage(message);
        
        // Mover el chat al principio de la lista
        chats.remove(chat);
        chats.insert(0, chat);
        
        notifyListeners();

        // Feedback táctil y sonoro
        if (message.sender.id != currentUser!.id) {
          print('DEBUG: Notificando nuevo mensaje de otro usuario');
          
          if (ChatSettings.vibrationEnabled) {
            HapticFeedback.vibrate();
          }
          
          if (ChatSettings.soundEnabled) {
            SnackbarService.playNotificationSound();
          }

          // Mostrar notificación si no estamos en ese chat y están habilitadas
          if (ChatService.activeChatId != chat.id && ChatSettings.notificationsEnabled) {
            SnackbarService.showNotification(
              title: chat.other.name ?? chat.other.username,
              message: message.text,
            );
          }
        }
      } else {
        print('DEBUG: Chat no encontrado en la lista local, recargando chats...');
        // Si el chat no existe en la lista local, recargar chats
        loadChats();
      }
    });

    // Listener para mensajes leídos
    ChatService.onEvent('messages_read', (data) {
      final chatId = data['chat_id'];
      final chat = chats.firstWhereOrNull((c) => c.id == chatId);
      if (chat != null) {
        chat.markAsRead();
        notifyListeners();
      }
    });

    // Listener para mensajes entregados
    ChatService.onEvent('message_delivered', (data) {
      final chatId = data['chat_id'];
      final messageId = data['message_id'];
      final chat = chats.firstWhereOrNull((c) => c.id == chatId);
      if (chat != null) {
        final msg = chat.messages.firstWhereOrNull((m) => m.id == messageId);
        if (msg != null && msg.status.index < MessageStatus.delivered.index) {
          msg.status = MessageStatus.delivered;
          notifyListeners();
        }
      }
    });

    // Listener para nuevos chats (cuando alguien nos contacta por primera vez)
    ChatService.onEvent('new_chat', (data) {
      print('DEBUG: ChatsController detectó nuevo chat vía socket, recargando...');
      loadChats();
    });

    ChatService.onEvent('chat_created', (data) {
      print('DEBUG: ChatsController detectó chat creado vía socket, recargando...');
      loadChats();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    // Es importante limpiar el listener si el controlador se destruye
    // Aunque si es global, no se destruirá hasta que se cierre la app
    super.dispose();
  }

  /// Cargar lista de chats desde backend
  Future<void> loadChats() async {
    if (currentUser == null) {
      print('DEBUG: loadChats abortado - currentUser es null');
      return;
    }

    print('DEBUG: loadChats iniciado para usuario ${currentUser!.username}');

    // Cargar de la API directamente (según petición del usuario)
    try {
      print('DEBUG: loadChats - Llamando a ChatService.getChats');
      final newList = await ChatService.getChats(currentUser!);
      print('DEBUG: loadChats - ${newList.length} chats recibidos de API');
      
      // Actualizar lista existente en lugar de reemplazarla por completo para no perder mensajes cargados
      for (var newChat in newList) {
        final index = chats.indexWhere((c) => c.id == newChat.id);
        if (index != -1) {
          final existingChat = chats[index];
          
          // Si el chat nuevo no trae mensajes pero el viejo sí, preservarlos
          if (newChat.messages.isEmpty && existingChat.messages.isNotEmpty) {
            newChat.messages = List.from(existingChat.messages);
          } 
          // Si ambos tienen mensajes, mezclarlos evitando duplicados
          else if (newChat.messages.isNotEmpty && existingChat.messages.isNotEmpty) {
            final existingIds = existingChat.messages.map((m) => m.id).toSet();
            final uniqueNewMessages = newChat.messages.where((m) => !existingIds.contains(m.id)).toList();
            
            // Combinar: los viejos que ya teníamos + los nuevos que vengan de la API
            final combinedMessages = List<Message>.from(existingChat.messages)..addAll(uniqueNewMessages);
            // Ordenar por timestamp
            combinedMessages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
            newChat.messages = combinedMessages;
          }
          
          chats[index] = newChat;
        } else {
          chats.add(newChat);
        }
      }

      // Ordenar por fecha de actualización (el más reciente primero)
      chats.sort((a, b) => (b.updatedAt ?? DateTime(0)).compareTo(a.updatedAt ?? DateTime(0)));
      
      notifyListeners();
    } catch (e) {
      print('⚠️ Error cargando chats de API: $e');
      
      // Fallback a caché solo si la API falla
      try {
        final cached = await OfflineSyncService.getCachedChats();
        if (cached.isNotEmpty && chats.isEmpty) {
          chats = cached.map((json) => Chat.fromJson(json, currentUser!)).toList();
          print('DEBUG: loadChats - Fallback a caché exitoso');
          notifyListeners();
        }
      } catch (cacheError) {
        print('⚠️ Error en fallback de caché: $cacheError');
      }
    }
  }

  /// Añadir nuevo chat manualmente
  void addChat(Chat chat) {
    chats.insert(0, chat);
    notifyListeners();
  }

  /// Actualizar chat existente
  void updateChat(Chat chat) {
    final index = chats.indexWhere((c) => c.id == chat.id);
    if (index != -1) {
      chats[index] = chat;
      notifyListeners();
    }
  }

  /// Obtener chat por ID
  Chat? getChatById(String id) {
    return chats.firstWhereOrNull((c) => c.id == id);
  }
}
