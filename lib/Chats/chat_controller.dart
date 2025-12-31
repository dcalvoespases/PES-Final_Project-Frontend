// chat_controller.dart
import 'dart:async';
import 'package:collection/collection.dart'; // Para firstWhereOrNull
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../core/services/offline_sync_service.dart';

import 'chat.dart';
import 'chat_service.dart';
import 'chat_settings.dart';
import 'message.dart';
import 'user.dart';
import '../core/utils/snackbar_service.dart';
import 'package:flutter/services.dart';

class ChatController extends ChangeNotifier {
  final Chat chat;
  final User currentUser;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  ChatController({required this.chat, required this.currentUser}) {
    loadMessages();
    setupSocketListener();
    markMessagesAsRead();
    _setupConnectivityListener();
  }

  void _setupConnectivityListener() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      if (results.any((r) => r != ConnectivityResult.none)) {
        print('DEBUG: ChatController detectó reconexión, refrescando mensajes...');
        loadMessages();
      }
    });
  }

  @override
  void dispose() {
    ChatService.removeListener(_onNewMessage);
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  /// Cargar historial de mensajes desde backend
  Future<void> loadMessages({int limit = 50}) async {
    try {
      print('DEBUG: loadMessages para chat ${chat.id}');
      final messages = await ChatService.fetchMessages(chat.id, currentUser.id, limit: limit);
      print('DEBUG: loadMessages - ${messages.length} mensajes recibidos');
      
      if (messages.isNotEmpty) {
        // Ordenar de más antiguo a más reciente (ASC)
        messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
        chat.messages = messages;
        hasMore = true; // Resetear paginación al cargar de nuevo
        notifyListeners();
      } else if (chat.messages.isEmpty) {
        // Si el servidor dice que está vacío y nosotros también, asegurar que está vacío
        chat.messages = [];
        notifyListeners();
      }
    } catch (e) {
      print('DEBUG: Error en loadMessages: $e');
    }
  }

  /// Enviar mensaje
  Future<void> sendMessage(String text, {List<String>? mediaUrls}) async {
    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: currentUser,
      receiver: chat.other,
      text: text,
      mediaUrls: mediaUrls ?? [],
      timestamp: DateTime.now(),
      status: MessageStatus.pending,
    );

    chat.addMessage(message);
    notifyListeners();

    // Verificar conectividad
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.none)) {
      // Guardar en cola local si no hay conexión
      await OfflineSyncService.queueMessage(
        chatId: chat.id,
        content: text,
        senderId: currentUser.id,
        receiverId: chat.other.id,
        media: mediaUrls,
      );
      return;
    }

    try {
      final sentMessage = await ChatService.sendMessage(
        chat.id,
        text,
        currentUser.id,
        chat.other.id,
        mediaUrls: mediaUrls,
      );

      // Reemplazar el mensaje temporal por el real del backend
      final index = chat.messages.indexWhere((m) => m.id == message.id);
      if (index != -1) chat.messages[index] = sentMessage;

      notifyListeners();
    } catch (e) {
      // Si falla el envío por red, marcar como fallido localmente
      final index = chat.messages.indexWhere((m) => m.id == message.id);
      if (index != -1) {
        chat.messages[index].status = MessageStatus.failed;
        notifyListeners();
      }
      
      // Guardar en cola local para reintento
      await OfflineSyncService.queueMessage(
        chatId: chat.id,
        content: text,
        senderId: currentUser.id,
        receiverId: chat.other.id,
        media: mediaUrls,
      );
    }
  }

  /// Cargar más mensajes (paginación)
  bool isLoadingMore = false;
  bool hasMore = true;

  Future<void> loadMoreMessages() async {
    if (isLoadingMore || !hasMore || chat.messages.isEmpty) return;

    isLoadingMore = true;
    notifyListeners();

    try {
      final firstMsgId = chat.messages.first.id;
      final olderMessages = await ChatService.fetchMessages(
        chat.id, 
        currentUser.id, 
        before: firstMsgId
      );

      if (olderMessages.isEmpty) {
        hasMore = false;
      } else {
        // Filtrar mensajes que ya existen para evitar duplicados
        final existingIds = chat.messages.map((m) => m.id).toSet();
        final uniqueOlderMessages = olderMessages.where((m) => !existingIds.contains(m.id)).toList();
        
        if (uniqueOlderMessages.isEmpty) {
          hasMore = false; // Si no hay mensajes nuevos únicos, ya no hay más que cargar
        } else {
          chat.messages.insertAll(0, uniqueOlderMessages);
          // Asegurar que toda la lista esté ordenada por tiempo (ASC)
          chat.messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
        }
      }
    } catch (e) {
      print('Error cargando más mensajes: $e');
    } finally {
      isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Marcar todos los mensajes como leídos
  Future<void> markMessagesAsRead() async {
    try {
      await ChatService.markChatAsRead(chat.id);
      chat.markAsRead();
      notifyListeners();
    } catch (e) {
      print('Error al marcar como leído: $e');
    }
  }

  /// Escuchar mensajes entrantes en tiempo real
  void setupSocketListener() {
    ChatService.onNewMessage(_onNewMessage);
    
    // Listener para cambios de estado (PENDING -> SENT -> FAILED)
    ChatService.onEvent('message_status_updated', (data) {
      final String? messageId = data['message_id']?.toString();
      final String? statusStr = data['status']?.toString().toLowerCase();
      
      if (messageId != null && statusStr != null) {
        final msg = chat.messages.firstWhereOrNull((m) => m.id == messageId);
        if (msg != null) {
          switch (statusStr) {
            case 'sent': msg.status = MessageStatus.sent; break;
            case 'delivered': msg.status = MessageStatus.delivered; break;
            case 'read': msg.status = MessageStatus.read; break;
            case 'failed': msg.status = MessageStatus.failed; break;
          }
          notifyListeners();
        }
      }
    });

    // Listener para mensajes leídos
    ChatService.onEvent('messages_read', (data) {
      final String? chatId = data['chat_id']?.toString();
      if (chatId == chat.id) {
        chat.markAsRead();
        notifyListeners();
      }
    });
  }

  void _onNewMessage(Map<String, dynamic> payload) {
    print('DEBUG: ChatController recibiendo mensaje socket: $payload');
    
    // Extraer chat_id de forma robusta (puede venir en la raíz o dentro de 'message')
    final String? incomingChatId = (payload['chat_id'] ?? payload['message']?['chat_id'])?.toString();
    print('DEBUG: incomingChatId: $incomingChatId, current chat.id: ${chat.id}');
    
    // Solo procesar si el mensaje pertenece a este chat
    if (incomingChatId != chat.id) {
      print('DEBUG: El mensaje no pertenece a este chat, ignorando.');
      return;
    }

    final msgJson = payload['message'] ?? payload; 

    // Determinar sender y receiver usando chat.me y chat.other
    final senderId = (msgJson['sender_id'] ?? msgJson['sender']?['id'])?.toString();
    print('DEBUG: senderId: $senderId, currentUser.id: ${currentUser.id}');
    
    final sender = senderId == currentUser.id ? currentUser : chat.other;
    final receiver = sender.id == currentUser.id ? chat.other : currentUser;

    final msg = Message.fromJson(
      json: msgJson,
      sender: sender,
      receiver: receiver,
    );

    // Evitar duplicados de forma robusta
    bool isDuplicate = false;
    
    // 1. Comprobar por ID real (si ya se actualizó por HTTP)
    if (chat.messages.any((m) => m.id == msg.id)) {
      isDuplicate = true;
    } 
    // 2. Si el mensaje es mío, comprobar si hay uno en estado 'pending' con el mismo contenido
    else if (sender.id == currentUser.id) {
      final pendingMsg = chat.messages.firstWhereOrNull(
        (m) => m.status == MessageStatus.pending && m.text == msg.text
      );
      if (pendingMsg != null) {
        // En lugar de añadirlo, actualizamos el ID del que ya tenemos
        print('DEBUG: Detectado mensaje propio vía socket, actualizando ID temporal...');
        final index = chat.messages.indexOf(pendingMsg);
        chat.messages[index] = msg;
        isDuplicate = true; // Marcamos como duplicado para no añadirlo de nuevo al final
      }
    }

    if (isDuplicate) {
      print('DEBUG: Mensaje duplicado o ya procesado, ignorando.');
      notifyListeners();
      return;
    }

    print('DEBUG: Añadiendo mensaje al chat y notificando UI');
    chat.addMessage(msg);
    notifyListeners();

    // Feedback si el mensaje es del otro usuario
    if (msg.sender.id != currentUser.id) {
      if (ChatSettings.vibrationEnabled) {
        HapticFeedback.lightImpact();
      }
      if (ChatSettings.soundEnabled) {
        SnackbarService.playNotificationSound();
      }
    }
  }
}
