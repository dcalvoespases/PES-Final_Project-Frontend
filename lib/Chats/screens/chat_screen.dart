// chat_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/chat_controller.dart';
import '../entities/chat.dart';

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

    // Cargar mensajes, marcar como leídos y socket ya inicializado en ChatController
    _controller.loadMessages();
    _controller.markAsRead();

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
              padding: const EdgeInsets.all(10),
              itemCount: controller.messages.length,
              itemBuilder: (context, index) {
                final msg = controller.messages[index];
                final isMe = msg.sender.id == controller.currentUser.id;

                return Align(
                  alignment:
                      isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.green[400] : Colors.white12,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      msg.text,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            color: Colors.black12,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(context)!.typeMessage,
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.send,
                    color: Colors.white,
                  ),
                  onPressed: _sendMessage,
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

