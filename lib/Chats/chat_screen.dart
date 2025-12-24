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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) return;

    _controller = context.read<ChatController>();

    _controller.loadMessages();
    _controller.markMessagesAsRead();
    _controller.setupSocketListener();

    // Escuchar cambios y hacer scroll automático
    _controller.addListener(_scrollToEnd);

    _initialized = true;
  }

  @override
  void dispose() {
    _controller.removeListener(_scrollToEnd);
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
      appBar: AppBar(
        backgroundColor: const Color(0xFF38A83F),
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage:
                  NetworkImage(widget.chat.other.avatarUrl ?? ''),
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
              itemCount: controller.chat.messages.length,
              itemBuilder: (context, index) {
                final msg = controller.chat.messages[index];
                final isMe =
                    msg.sender.id == controller.currentUser.id;

                return Align(
                  alignment:
                      isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin:
                        const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isMe
                          ? Colors.green[400]
                          : Colors.white12,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      msg.text,
                      style:
                          const TextStyle(color: Colors.white),
                    ),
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
            color: Colors.black12,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: InputDecoration(
                      hintText:
                          AppLocalizations.of(context)!.typeMessage,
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
          ),
        ],
      ),
    );
  }
}
