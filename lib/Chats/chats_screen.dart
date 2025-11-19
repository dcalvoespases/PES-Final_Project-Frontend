// chats_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../nav_bar.dart';
import '../l10n/app_localizations.dart';
import 'sample_chat.dart'; // <-- importamos la pantalla de ejemplo

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  final Color backgroundColor = const Color(0xFF38A83F);

  // 💬 Lista de chats (antes fakeChats)
  List<Map<String, dynamic>> chats = [];

  @override
  void initState() {
    super.initState();
    _loadChats(); // Cargar chats al iniciar (placeholder)
  }

  // 🔹 Placeholder para cargar chats desde backend
  Future<void> _loadChats() async {
    // Temporal: datos de prueba
    setState(() {
      chats = [
        {
          'id': 'chat1',
          'name': 'Marta',
          'lastMessage': 'De acuerdo!!',
          'image':
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTBBL0wZkKc0BaJDo3kDOlmjU5BFLMpCh4D9A&s',
        },
        {
          'id': 'chat2',
          'name': 'Carlos',
          'lastMessage': 'Perfee',
          'image':
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTJM1dUaoL8kqjZ5zfUhacQHIMF41uP1psAKQ&s',
        },
      ];
    });
  }

  // 🔹 Abrir chat individual
  void _openChat(Map<String, dynamic> chat) {
    if (chat['name'] == 'Marta') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ChatScreenMock()),
      );
    } else {
      print('Abrir chat con: ${chat['name']} (no implementado)');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // 🔝 Cabecera superior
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
                    onPressed: () {
                      // (Futuro) búsqueda de chats
                    },
                    icon: const Icon(Icons.search, color: Colors.white, size: 28),
                  ),
                ],
              ),
            ),

            // 💬 Lista de chats
            Padding(
              padding: const EdgeInsets.only(top: 70, bottom: 70),
              child: ListView.builder(
                itemCount: chats.length,
                itemBuilder: (context, index) {
                  final chat = chats[index];
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(chat['image'] ?? ''),
                        radius: 26,
                      ),
                      title: Text(
                        chat['name'] ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      subtitle: Text(
                        chat['lastMessage'] ?? '',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      onTap: () => _openChat(chat),
                    ),
                  );
                },
              ),
            ),

            // 🔽 Barra inferior (reutilizable)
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
