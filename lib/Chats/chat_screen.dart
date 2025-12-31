// chat_screen.dart
import 'package:flutter/material.dart';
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
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF38A83F),
        title: Row(
          children: [
            Builder(
              builder: (context) {
                final url = widget.chat.other.avatarUrl;
                final hasUrl = url != null && url.isNotEmpty && url.startsWith('http');
                return CircleAvatar(
                  backgroundImage: hasUrl ? NetworkImage(url) : null,
                  child: !hasUrl ? const Icon(Icons.person) : null,
                );
              },
            ),
            const SizedBox(width: 10),
            Text(widget.chat.other.name ?? widget.chat.other.username),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(10),
              itemCount: controller.chat.messages.length + (controller.isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (controller.isLoadingMore && index == 0) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(strokeWidth: 2),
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
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isMe
                              ? Colors.green[600]
                              : Colors.grey[800],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          msg.text,
                          style:
                              const TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                      if (isMe)
                        Padding(
                          padding: const EdgeInsets.only(right: 4, bottom: 4),
                          child: Text(
                            msg.status.name.toUpperCase(),
                            style: TextStyle(fontSize: 10, color: Colors.grey[600]),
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
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    style: const TextStyle(color: Colors.black87),
                    decoration: InputDecoration(
                      hintText:
                          AppLocalizations.of(context)!.typeMessage,
                      hintStyle: const TextStyle(color: Colors.black54),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.send,
                    color: Color(0xFF38A83F),
                  ),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
