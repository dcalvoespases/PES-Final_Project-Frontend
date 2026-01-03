// chat_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/chat_controller.dart';
import '../entities/chat.dart';
import '../entities/message.dart';
import '../services/chat_service.dart';
import '../../core/services/connectivity_controller.dart';

class ChatScreen extends StatefulWidget {
  final Chat chat;

  const ChatScreen({required this.chat, super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const Color pageBackground = Color(0xFFF5F5F5);
  static const Color accentColor = Color(0xFF1B5E20);

  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late ChatController _controller;
  bool _initialized = false;

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _onScroll() {
    // Solo cargar más si estamos cerca del tope superior (scroll < 100)
    // y si no estamos ya cargando, y si hay mensajes para usar como referencia
    if (_scrollController.position.pixels <= 100 && 
        !_controller.isLoadingMore && 
        _controller.hasMore &&
        _controller.messages.isNotEmpty) {
      _controller.loadMoreMessages();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) return;

    _controller = context.read<ChatController>();
    ChatService.activeChatId = widget.chat.id;

    // Configurar listeners ANTES de operaciones async
    _controller.addListener(_scrollToEnd);
    _scrollController.addListener(_onScroll);

    _initialized = true;
    
    // Cargar datos en el siguiente frame, DESPUÉS de didChangeDependencies
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.initialize();
      }
    });
  }

  @override
  void dispose() {
    ChatService.activeChatId = null;
    _controller.removeListener(_scrollToEnd);
    _scrollController.removeListener(_onScroll);
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _controller.sendMessage(text).catchError((e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al enviar mensaje: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    });
    _textController.clear();
  }

  void _showRetryOptions(Message msg) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.refresh, color: accentColor),
              title: const Text('Reintentar envío'),
              onTap: () {
                Navigator.pop(context);
                _controller.resendMessage(msg);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Cancelar envío'),
              onTap: () {
                Navigator.pop(context);
                _controller.cancelMessage(msg);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showOwnMessageOptions(Message msg) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Eliminar mensaje'),
              onTap: () {
                Navigator.pop(context);
                _confirmDeleteMessage(msg);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteMessage(Message msg) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar mensaje'),
        content: const Text('¿Estás seguro de que quieres eliminar este mensaje? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _controller.deleteMessage(msg.id).catchError((e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error al eliminar: $e'), backgroundColor: Colors.red),
                  );
                }
              });
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIcon(MessageStatus status) {
    switch (status) {
      case MessageStatus.pending:
        return const Icon(Icons.access_time, size: 12, color: Colors.white70);
      case MessageStatus.sending:
        return const SizedBox(
          width: 10,
          height: 10,
          child: CircularProgressIndicator(strokeWidth: 1, color: Colors.white70),
        );
      case MessageStatus.sent:
        return const Icon(Icons.check, size: 12, color: Colors.white70);
      case MessageStatus.delivered:
        return const Icon(Icons.done_all, size: 12, color: Colors.white70);
      case MessageStatus.read:
        return const Icon(Icons.done_all, size: 12, color: Colors.cyanAccent);
      case MessageStatus.failed:
        return const Icon(Icons.error_outline, size: 14, color: Colors.redAccent);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ChatController>();

    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: pageBackground,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Row(
          children: [
            Builder(
              builder: (context) {
                final url = widget.chat.other.avatarUrl;
                final hasUrl = url != null && url.isNotEmpty && url.startsWith('http');
                return CircleAvatar(
                  backgroundColor: Colors.grey[300],
                  backgroundImage: hasUrl ? NetworkImage(url) : null,
                  radius: 20,
                  child: !hasUrl ? const Icon(Icons.person, color: Colors.white) : null,
                );
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.chat.other.name ?? widget.chat.other.username,
                style: GoogleFonts.montserrat(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (controller.connectivity != null && !controller.connectivity!.isOnline)
            Container(
              width: double.infinity,
              color: Colors.orange.shade100,
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
              child: Row(
                children: [
                  const Icon(Icons.wifi_off, size: 16, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text(
                    'Sin conexión. Los mensajes se enviarán al reconectar.',
                    style: GoogleFonts.montserrat(fontSize: 12, color: Colors.orange.shade900),
                  ),
                ],
              ),
            ),
          Expanded(
            child: Stack(
              children: [
                if (controller.error != null && controller.messages.isEmpty)
                  Positioned.fill(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red, size: 48),
                            const SizedBox(height: 16),
                            Text(
                              'Error de conexión',
                              style: GoogleFonts.montserrat(
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              controller.error!,
                              textAlign: TextAlign.center,
                              maxLines: 10,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.montserrat(color: Colors.red.shade700, fontSize: 13),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Verifica que el servidor esté corriendo y la IP en el .env sea correcta.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.montserrat(color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (controller.messages.isEmpty && !controller.isLoading && controller.error == null)
                  Center(
                    child: Text(
                      'No hay mensajes aún',
                      style: GoogleFonts.montserrat(color: Colors.grey),
                    ),
                  ),
                ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(10),
                  itemCount: controller.messages.length + (controller.isLoadingMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == 0 && controller.isLoadingMore) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(8.0),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    }

                    final msgIndex = controller.isLoadingMore ? index - 1 : index;
                    final msg = controller.messages[msgIndex];
                    final isMe = msg.sender.id == controller.currentUser.id;

                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment:
                            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onLongPress: isMe && msg.isDeleted != true
                                ? (msg.status == MessageStatus.failed 
                                    ? () => _showRetryOptions(msg) 
                                    : () => _showOwnMessageOptions(msg))
                                : null,
                            onTap: isMe && msg.status == MessageStatus.failed 
                                ? () => _showRetryOptions(msg) 
                                : null,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.of(context).size.width * 0.75,
                              ),
                              decoration: BoxDecoration(
                                color: msg.isDeleted == true
                                    ? Colors.grey[200]
                                    : (isMe 
                                        ? (msg.status == MessageStatus.failed ? Colors.red.shade400 : accentColor)
                                        : Colors.white),
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(16),
                                  topRight: const Radius.circular(16),
                                  bottomLeft: Radius.circular(isMe ? 16 : 0),
                                  bottomRight: Radius.circular(isMe ? 0 : 16),
                                ),
                                border: msg.isDeleted == true ? Border.all(color: Colors.grey[300]!) : null,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    msg.text,
                                    style: GoogleFonts.montserrat(
                                      color: msg.isDeleted == true 
                                          ? Colors.grey[600] 
                                          : (isMe ? Colors.white : Colors.black87),
                                      fontSize: 15,
                                      fontStyle: msg.isDeleted == true ? FontStyle.italic : FontStyle.normal,
                                      height: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${msg.timestamp.hour}:${msg.timestamp.minute.toString().padLeft(2, '0')}',
                                        style: GoogleFonts.montserrat(
                                          color: msg.isDeleted == true
                                              ? Colors.grey[400]
                                              : (isMe ? Colors.white.withOpacity(0.7) : Colors.black45),
                                          fontSize: 10,
                                        ),
                                      ),
                                      if (isMe && msg.isDeleted != true) ...[
                                        const SizedBox(width: 4),
                                        _buildStatusIcon(msg.status),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (isMe && msg.status == MessageStatus.failed)
                            Padding(
                              padding: const EdgeInsets.only(right: 4, bottom: 4),
                              child: Text(
                                'Error al enviar. Toca para reintentar.',
                                style: GoogleFonts.montserrat(
                                  fontSize: 9,
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          if (isMe && msg.status != MessageStatus.read && msg.status != MessageStatus.failed)
                            Padding(
                              padding: const EdgeInsets.only(right: 4, bottom: 4),
                              child: Text(
                                msg.status == MessageStatus.pending 
                                    ? 'PENDENT D\'ENVIAMENT' 
                                    : msg.status.name.toUpperCase(),
                                style: GoogleFonts.montserrat(
                                  fontSize: 8,
                                  color: msg.status == MessageStatus.pending ? Colors.orange : Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
                if (controller.isLoading && controller.messages.isEmpty)
                  const Center(
                    child: CircularProgressIndicator(),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: pageBackground,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: TextField(
                        controller: _textController,
                        style: GoogleFonts.montserrat(
                          color: Colors.black87,
                          fontSize: 15,
                        ),
                        decoration: InputDecoration(
                          hintText: AppLocalizations.of(context)!.typeMessage,
                          hintStyle: GoogleFonts.montserrat(
                            color: Colors.black45,
                            fontSize: 15,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      height: 48,
                      width: 48,
                      decoration: const BoxDecoration(
                        color: accentColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

