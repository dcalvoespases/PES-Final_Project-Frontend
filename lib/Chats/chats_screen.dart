// chats_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../nav_bar.dart';
import '../l10n/app_localizations.dart';
import 'chats_controller.dart';
import 'sample_chat.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  final Color backgroundColor = const Color(0xFF38A83F);

  List<Map<String, dynamic>> chats = [];

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  Future<void> _loadChats() async {
    final url = Uri.parse("https://tu-backend.com/api/chats");

    final res = await http.get(url, headers: {
      "Content-Type": "application/json",
      "Accept": "application/json",
    });

    if (res.statusCode != 200) return;

    final data = jsonDecode(res.body) as List<dynamic>;

    setState(() {
      chats = data.map((c) {
        final other = c["other_user"];
        final last = c["last_message"];

        return {
          "id": c["id"],
          "name": "${other["name"]} ${other["surname"]}",
          "lastMessage": last?["content"] ?? "",
          "image": other["profile_picture"],
        };
      }).toList();
    });
  }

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
                    icon: const Icon(Icons.search, color: Colors.white, size: 28),
                  ),
                ],
              ),
            ),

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
