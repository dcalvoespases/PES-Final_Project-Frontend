// chats_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../nav_bar.dart';
import '../../core/services/connectivity_controller.dart';
import '../controllers/chat_controller.dart';
import '../controllers/chats_controller.dart';
import '../entities/chat.dart';
import 'chat_screen.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  static const Color pageBackground = Color(0xFFF5F5F5);
  static const Color accentColor = Color(0xFF4E8138);

  late ChatsController _controller;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;

    _controller = context.read<ChatsController>();
    // Usar addPostFrameCallback para evitar notifyListeners durante el build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.loadChats();
    });

    _initialized = true;
  }

  void _openChat(Chat chat) {
    if (_controller.currentUser == null) return;
    
    final connectivity = context.read<ConnectivityController>();
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => ChatController(
            chat: chat,
            currentUser: _controller.currentUser!,
            connectivity: connectivity,
          ),
          child: ChatScreen(chat: chat),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ChatsController>();

    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: pageBackground,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Center(
          child: Text(
            AppLocalizations.of(context)!.chatsTitle,
            style: GoogleFonts.montserrat(
              color: Colors.black,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.search,
              color: Colors.black,
              size: 28,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (controller.error != null)
            Container(
              width: double.infinity,
              color: Colors.red.shade100,
              padding: const EdgeInsets.all(12),
              child: Text(
                'Error de conexión: ${controller.error}\nVerifica la IP en tu archivo .env',
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.montserrat(color: Colors.red.shade900, fontSize: 12),
              ),
            ),
          Expanded(
            child: controller.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: accentColor),
                  )
                : controller.chats.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.chat_bubble_outline,
                                size: 80, color: Colors.grey[400]),
                            const SizedBox(height: 20),
                            Text(
                              'No tienes chats todavía',
                              style: GoogleFonts.montserrat(
                                color: Colors.grey[600],
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: () => controller.loadChats(),
                              icon: const Icon(Icons.refresh),
                              label: const Text('Actualizar'),
                              style: ElevatedButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: accentColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        itemCount: controller.chats.length,
                        itemBuilder: (context, index) {
                          final chat = controller.chats[index];
                          final lastMessage = chat.lastMessagePreview;
                          final unreadCount = chat.unreadCount;

                          return Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              leading: Stack(
                                children: [
                                  Builder(
                                    builder: (context) {
                                      final url = chat.other.avatarUrl;
                                      final hasUrl = url != null &&
                                          url.isNotEmpty &&
                                          url.startsWith('http');
                                      return CircleAvatar(
                                        backgroundColor: Colors.grey[200],
                                        backgroundImage:
                                            hasUrl ? NetworkImage(url) : null,
                                        radius: 28,
                                        child: !hasUrl
                                            ? const Icon(Icons.person,
                                                color: Colors.grey, size: 30)
                                            : null,
                                      );
                                    },
                                  ),
                                  if (unreadCount > 0)
                                    Positioned(
                                      right: 0,
                                      top: 0,
                                      child: Container(
                                        width: 14,
                                        height: 14,
                                        decoration: BoxDecoration(
                                          color: accentColor,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: Colors.white, width: 2),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              title: Text(
                                chat.other.name ?? chat.other.username,
                                style: GoogleFonts.montserrat(
                                  color: Colors.black87,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  lastMessage,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.montserrat(
                                    color: unreadCount > 0
                                        ? Colors.black87
                                        : Colors.black54,
                                    fontWeight: unreadCount > 0
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    _formatTime(chat.updatedAt),
                                    style: GoogleFonts.montserrat(
                                      color: Colors.grey[500],
                                      fontSize: 12,
                                    ),
                                  ),
                                  if (unreadCount > 0) ...[
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: accentColor,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        unreadCount.toString(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              onTap: () => _openChat(chat),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      bottomNavigationBar: const NavBar(currentScreen: 'chats'),
    );
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    if (now.day == date.day &&
        now.month == date.month &&
        now.year == date.year) {
      return '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    }
    return '${date.day}/${date.month}';
  }
}
