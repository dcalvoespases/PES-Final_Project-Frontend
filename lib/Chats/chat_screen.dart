// chat_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import 'chat.dart';
import 'chat_controller.dart';
import 'chat_service.dart';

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
        _controller.chat.messages.isNotEmpty) {
      _controller.loadMoreMessages();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) return;

    _controller = context.read<ChatController>();
    ChatService.activeChatId = widget.chat.id;

    _controller.loadMessages();
    _controller.markMessagesAsRead();
    _controller.setupSocketListener();

    // Escuchar cambios y hacer scroll automático
    _controller.addListener(_scrollToEnd);
    _scrollController.addListener(_onScroll);

    _initialized = true;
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

    _controller.sendMessage(text);
    _textController.clear();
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
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: controller.chat.messages.length + (controller.isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (controller.isLoadingMore && index == 0) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(accentColor)),
                    ),
                  );
                }
                
                final msgIndex = controller.isLoadingMore ? index - 1 : index;
                final msg = controller.chat.messages[msgIndex];
                final isMe =
                    msg.sender.id == controller.currentUser.id;

                return Align(
                  alignment:
                      isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin:
                            const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.75,
                        ),
                        decoration: BoxDecoration(
                          color: isMe
                              ? accentColor
                              : Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft: Radius.circular(isMe ? 16 : 0),
                            bottomRight: Radius.circular(isMe ? 0 : 16),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          msg.text,
                          style: GoogleFonts.montserrat(
                            color: isMe ? Colors.white : Colors.black87,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (isMe)
                        Padding(
                          padding: const EdgeInsets.only(right: 4, bottom: 8),
                          child: Text(
                            msg.status.name.toUpperCase(),
                            style: GoogleFonts.montserrat(
                              fontSize: 9, 
                              color: Colors.grey[600],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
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
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _textController,
                        style: GoogleFonts.montserrat(color: Colors.black87),
                        decoration: InputDecoration(
                          hintText:
                              AppLocalizations.of(context)!.typeMessage,
                          hintStyle: GoogleFonts.montserrat(color: Colors.black54),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      color: accentColor,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.send,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: _sendMessage,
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

