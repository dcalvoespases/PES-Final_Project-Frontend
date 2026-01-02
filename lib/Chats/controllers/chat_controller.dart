import 'dart:async';
import 'package:flutter/material.dart';
import '../entities/chat.dart';
import '../entities/message.dart';
import '../entities/user.dart';
import '../services/chat_service.dart';
import '../socket_io_client/socket_io_client.dart';
import '../../core/services/connectivity_controller.dart';
import '../../core/services/offline_sync_service.dart';
import '../../core/network/api_config.dart';

class ChatController extends ChangeNotifier {
  final Chat chat;
  final User currentUser;
  final ConnectivityController? connectivity;
  List<Message> messages = [];
  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;
  String? error;

  final SocketIOClient _socket = SocketIOClient();
  StreamSubscription? _syncSubscription;

  ChatController({
    required this.chat,
    required this.currentUser,
    this.connectivity,
  }) {
    _initSocket();
    connectivity?.addListener(_onConnectivityChanged);
    
    _syncSubscription = OfflineSyncService.syncStream.listen((chatId) {
      if (chatId == chat.id) {
        print('Mensaje sincronizado offline para este chat, refrescando...');
        loadMessages(silent: true);
      }
    });

    // Listener para reconexión del socket
    _socket.on('connect', (_) {
      print('Socket reconectado en ChatController, refrescando mensajes...');
      loadMessages(silent: true);
    });
  }

  /// Llamar desde el State una sola vez después de didChangeDependencies
  Future<void> initialize() async {
    await loadMessages();
    await markAsRead();
  }

  @override
  void dispose() {
    connectivity?.removeListener(_onConnectivityChanged);
    _syncSubscription?.cancel();
    _socket.off('connect');
    _socket.removeMessageListener(_onNewMessage);
    super.dispose();
  }

  void _onConnectivityChanged() {
    if (connectivity?.isOnline ?? false) {
      // Al recuperar conexión, intentar enviar los pendientes locales primero
      _resendPendingMessages();
      // Y refrescar el resto
      loadMessages(silent: true);
    }
  }

  Future<void> _resendPendingMessages() async {
    // Buscamos mensajes que estén en estado pending o failed
    final pending = messages.where((m) => 
      m.status == MessageStatus.pending || m.status == MessageStatus.failed
    ).toList();
    
    if (pending.isEmpty) return;

    for (var msg in pending) {
      try {
        // Cambiar a "sending" para feedback visual
        final index = messages.indexOf(msg);
        if (index != -1) {
          messages[index].status = MessageStatus.sending;
          notifyListeners();
        }

        final sentMsg = await ChatService.sendMessage(
          chat.id, 
          msg.text, 
          currentUser, 
          chat.other, 
          media: msg.mediaUrls
        );

        // Reemplazar el mensaje en la lista con el real del servidor
        if (index != -1) {
          messages[index] = sentMsg;
          notifyListeners();
        }

        // Eliminar de la cola offline para evitar que OfflineSyncService lo envíe otra vez
        await OfflineSyncService.deleteQueuedMessage(chat.id, msg.text);
        
      } catch (e) {
        print('Error re-enviando mensaje pendiente: $e');
        final index = messages.indexOf(msg);
        if (index != -1) {
          messages[index].status = MessageStatus.failed;
          notifyListeners();
        }
      }
    }
  }

  void _initSocket() async {
    try {
      await _socket.connect(ApiConfig.socketUrl);
      _socket.addMessageListener(_onNewMessage);
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  void _onNewMessage(Map<String, dynamic> payload) {
    // Manejar eventos de lectura y estado
    if (payload['type'] == 'messages_read') {
      if (payload['chat_id'] == chat.id) {
        for (var m in messages) {
          if (m.sender.id == currentUser.id) {
            m.status = MessageStatus.read;
          }
        }
        notifyListeners();
      }
      return;
    }

    if (payload['type'] == 'message_deleted') {
      final msgId = payload['message_id'] ?? payload['id'];
      final index = messages.indexWhere((m) => m.id == msgId);
      if (index != -1) {
        // Actualizar a mensaje eliminado (Soft Delete)
        final oldMsg = messages[index];
        messages[index] = Message(
          id: oldMsg.id,
          sender: oldMsg.sender,
          receiver: oldMsg.receiver,
          text: 'Mensaje eliminado',
          timestamp: oldMsg.timestamp,
          status: oldMsg.status,
          isDeleted: true,
        );
        notifyListeners();
      }
      return;
    }

    if (payload['type'] == 'message_status_updated') {
      final msgId = payload['message_id'];
      final statusStr = payload['status'].toString().toUpperCase(); 
      final index = messages.indexWhere((m) => m.id == msgId);
      if (index != -1) {
        switch (statusStr) {
          case 'SENT':
            messages[index].status = MessageStatus.sent;
            break;
          case 'DELIVERED':
            messages[index].status = MessageStatus.delivered;
            break;
          case 'READ':
            messages[index].status = MessageStatus.read;
            break;
          case 'FAILED':
            messages[index].status = MessageStatus.failed;
            break;
        }
        notifyListeners();
      }
      return;
    }

    if (payload['chat_id'] != chat.id) return;

    final msgJson = payload['message'] ?? payload;
    
    // Evitar duplicados por ID o por contenido si es muy reciente (para mensajes propios)
    final msgId = (msgJson['id'] ?? msgJson['message_id'] ?? '').toString();
    final msgText = (msgJson['content'] ?? msgJson['text'] ?? '').toString();
    
    final existing = messages.any((m) => 
      (msgId.isNotEmpty && m.id == msgId) || 
      (m.text == msgText && m.sender.id == (msgJson['sender_id'] ?? msgJson['senderId']) && 
       DateTime.now().difference(m.timestamp).inSeconds < 5)
    );
    
    if (existing) return;

    final sender = (msgJson['sender_id'] ?? msgJson['senderId']) == currentUser.id ? currentUser : chat.other;
    final receiver = sender.id == currentUser.id ? chat.other : currentUser;
    final message = chat.createMessageFromJson(msgJson, sender, receiver);

    messages.add(message);
    notifyListeners();

    // Marcar como leído automáticamente si estamos en la pantalla
    if (ChatService.activeChatId == chat.id) {
      markAsRead();
    }
  }

  Future<void> loadMessages({int limit = 50, bool silent = false}) async {
    if (!silent) {
      isLoading = true;
      error = null;
      notifyListeners();
    }

    try {
      final fetchedMessages = await ChatService.getMessages(chat.id, currentUser, limit: limit);
      final newMessages = fetchedMessages.reversed.toList();
      
      // Preservar mensajes locales que aún no se han enviado (pending, sending, failed)
      final localPending = messages.where((m) => 
        m.status == MessageStatus.pending || 
        m.status == MessageStatus.sending || 
        m.status == MessageStatus.failed
      ).toList();

      // Evitar duplicados: si un mensaje local ya está en los nuevos del servidor, quitarlo de localPending
      localPending.removeWhere((lp) => newMessages.any((nm) => 
        nm.id == lp.id || (nm.text == lp.text && nm.sender.id == lp.sender.id && (nm.timestamp.difference(lp.timestamp).inSeconds.abs() < 60))
      ));

      messages = [...newMessages, ...localPending];
      // Ordenar por timestamp por si acaso
      messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      
      hasMore = fetchedMessages.length >= limit;
    } catch (e) {
      if (!silent) error = e.toString();
    } finally {
      if (!silent) isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreMessages({int limit = 50}) async {
    if (isLoadingMore || !hasMore || messages.isEmpty) return;
    isLoadingMore = true;
    notifyListeners();

    try {
      final firstMessageId = messages.first.id;
      final moreMessages = await ChatService.getMessages(
        chat.id,
        currentUser,
        limit: limit,
        before: firstMessageId,
      );
      if (moreMessages.isEmpty) {
        hasMore = false;
      } else {
        // Revertimos los mensajes antiguos y los insertamos al principio
        messages.insertAll(0, moreMessages.reversed.toList());
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> sendMessage(String text, {List<String>? media}) async {
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final pendingMessage = Message(
      id: tempId,
      sender: currentUser,
      receiver: chat.other,
      text: text,
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
    );

    // Añadir localmente de inmediato
    messages.add(pendingMessage);
    notifyListeners();

    try {
      if (connectivity?.isOnline ?? true) {
        final message = await ChatService.sendMessage(chat.id, text, currentUser, chat.other, media: media);
        // Reemplazar el temporal con el real del servidor
        final index = messages.indexWhere((m) => m.id == tempId);
        if (index != -1) {
          messages[index] = message;
        }
      } else {
        // Guardar en cola offline
        await OfflineSyncService.queueMessage(
          chatId: chat.id,
          content: text,
          senderId: currentUser.id,
          receiverId: chat.other.id,
          media: media,
        );
        // El mensaje se queda en estado "pending" visualmente
        final index = messages.indexWhere((m) => m.id == tempId);
        if (index != -1) {
          messages[index].status = MessageStatus.pending;
        }
      }
      notifyListeners();
    } catch (e) {
      // Si falla el envío pero estamos online, marcar error
      final index = messages.indexWhere((m) => m.id == tempId);
      if (index != -1) {
        messages[index].status = MessageStatus.failed;
      }
      error = e.toString();
      notifyListeners();
    }
  }

  Future<void> resendMessage(Message message) async {
    // Eliminar el mensaje fallido de la lista para re-insertarlo como "sending"
    messages.removeWhere((m) => m.id == message.id);
    notifyListeners();
    
    // Re-enviar usando la lógica normal
    await sendMessage(message.text, media: message.mediaUrls);
  }

  void cancelMessage(Message message) {
    messages.removeWhere((m) => m.id == message.id);
    notifyListeners();
  }

  Future<void> deleteMessage(String messageId) async {
    final index = messages.indexWhere((m) => m.id == messageId);
    if (index == -1) return;

    final message = messages[index];
    
    // Validar límite de 5 minutos localmente para mejor UX
    final difference = DateTime.now().difference(message.timestamp);
    if (difference.inMinutes >= 5) {
      throw Exception('El tiempo para eliminar este mensaje (5 min) ha expirado.');
    }

    try {
      await ChatService.deleteMessage(chat.id, messageId);
      
      // Actualizar localmente (Soft Delete)
      messages[index] = Message(
        id: message.id,
        sender: message.sender,
        receiver: message.receiver,
        text: 'Mensaje eliminado',
        timestamp: message.timestamp,
        status: message.status,
        isDeleted: true,
      );
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
      rethrow;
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
}
