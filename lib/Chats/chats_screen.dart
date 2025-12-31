// chats_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../nav_bar.dart';
import '../l10n/app_localizations.dart';
import 'chats_controller.dart';
import 'chat_controller.dart';
import 'chat.dart';
import 'chat_screen.dart';

import '../l10n/app_localizations.dart';
import '../nav_bar.dart';
import 'chat.dart';
import 'chat_controller.dart';
import 'chat_screen.dart';
import 'chat_service.dart';
import 'chats_controller.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  final Color backgroundColor = const Color(0xFF38A83F);

  late ChatsController _controller;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) return;

    _controller = context.read<ChatsController>();
    _controller.loadChats();

    _initialized = true;
  }

  void _openChat(Chat chat) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => ChatController(
            chat: chat,
            currentUser: chat.me,
          ),
          child: ChatScreen(chat: chat),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ChatsController>();
    print('DEBUG: ChatsScreen build - Cantidad de chats: ${controller.chats.length}');

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 24),
                  Text(
                    AppLocalizations.of(context)!.chatsTitle,
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.search,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 70, bottom: 70),
              child: controller.chats.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.chat_bubble_outline,
                              size: 80, color: Colors.white54),
                          const SizedBox(height: 20),
                          Text(
                            'No tienes chats todavía',
                            style: GoogleFonts.montserrat(
                              color: Colors.white70,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: () => controller.loadChats(),
                            child: const Text('Actualizar'),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: controller.chats.length,
                      itemBuilder: (context, index) {
                  final chat = controller.chats[index];                        print('DEBUG: Renderizando chat item $index: ${chat.id} con ${chat.other.username}');                  final lastMessage = chat.messages.isNotEmpty
                      ? chat.messages.last.text
                      : '';
                  final unreadCount = chat.unreadCount;

                  return Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: Builder(
                        builder: (context) {
                          final url = chat.other.avatarUrl;
                          final hasUrl = url != null && url.isNotEmpty && url.startsWith('http');
                          return CircleAvatar(
                            backgroundImage: hasUrl ? NetworkImage(url) : null,
                            radius: 26,
                            child: !hasUrl ? const Icon(Icons.person) : null,
                          );
                        },
                      ),
                      title: Text(
                        chat.other.name ?? chat.other.username,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      subtitle: Text(
                        lastMessage,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      trailing: unreadCount > 0
                          ? Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                unreadCount.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            )
                          : null,
                      onTap: () => _openChat(chat),
                    ),
                  );
                },
              ),
            ),
            const Align(
              alignment: Alignment.bottomCenter,
              child: NavBar(currentScreen: 'chats'),
            ),
          ],
        ),
      ),
    );
  }
}
