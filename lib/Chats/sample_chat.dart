// chat_screen_mock.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';


class ChatScreenMock extends StatefulWidget {
  const ChatScreenMock({super.key});

  @override
  State<ChatScreenMock> createState() => _ChatScreenMockState();
}

class _ChatScreenMockState extends State<ChatScreenMock> {
  final TextEditingController inputController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final List<Map<String, dynamic>> messages = [
    {'sender': 'other', 'text': 'Hola! ¿Qué tal?', 'timestamp': DateTime.now().subtract(const Duration(minutes: 60))},
    {'sender': 'me', 'text': '¡Hola Marta! Todo bien, ¿y tú?', 'timestamp': DateTime.now().subtract(const Duration(minutes: 58)), 'read': true},
    {'sender': 'other', 'text': 'Bien también! ¿Quieres quedar mañana?', 'timestamp': DateTime.now().subtract(const Duration(minutes: 55))},
    {'sender': 'me', 'text': 'Sí, perfecto. ¿A qué hora?', 'timestamp': DateTime.now().subtract(const Duration(minutes: 53)), 'read': false},
    {'sender': 'other', 'text': '¿Sobre las 18:00?', 'timestamp': DateTime.now().subtract(const Duration(minutes: 50))},
    {'sender': 'me', 'text': 'Genial, nos vemos allí.', 'timestamp': DateTime.now().subtract(const Duration(minutes: 48)), 'read': true},
    {'sender': 'other', 'text': 'Perfecto! Hasta mañana 😊', 'timestamp': DateTime.now().subtract(const Duration(minutes: 45))},
    {'sender': 'other', 'text': 'Recuerda traer los documentos importantes.', 'timestamp': DateTime.now().subtract(const Duration(minutes: 43))},
    {'sender': 'me', 'text': 'Claro, no lo olvidaré.', 'timestamp': DateTime.now().subtract(const Duration(minutes: 40)), 'read': false},
    {'sender': 'other', 'text': 'También recuerda la reunión del jueves.', 'timestamp': DateTime.now().subtract(const Duration(minutes: 38))},
    {'sender': 'me', 'text': 'Perfecto, lo apunto en la agenda.', 'timestamp': DateTime.now().subtract(const Duration(minutes: 35)), 'read': true},
    {'sender': 'other', 'text': 'Gracias! Nos vemos entonces.', 'timestamp': DateTime.now().subtract(const Duration(minutes: 33))},
    {'sender': 'me', 'text': 'Hasta mañana!', 'timestamp': DateTime.now().subtract(const Duration(minutes: 30)), 'read': true},
    {'sender': 'other', 'text': 'Bye! 😄', 'timestamp': DateTime.now().subtract(const Duration(minutes: 28))},
  ];

  void _send() {
    final text = inputController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      messages.add({'sender': 'me', 'text': text, 'timestamp': DateTime.now(), 'read': false});
    });
    inputController.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatTimestamp(DateTime? timestamp) {
    return DateFormat('dd/MM/yy HH:mm').format(timestamp ?? DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFF38A83F);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        titleSpacing: 0,
        title: Row(
          children: [
            const CircleAvatar(
              radius: 20,
              backgroundImage: NetworkImage(
                  'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTBBL0wZkKc0BaJDo3kDOlmjU5BFLMpCh4D9A&s'),
            ),
            const SizedBox(width: 10),
            Text(
              'Marta',
              style: GoogleFonts.montserrat(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isMe = msg['sender'] == 'me';
                final timestamp = msg['timestamp'] as DateTime? ?? DateTime.now();
                final read = msg['read'] ?? false;

                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.greenAccent.shade700 : Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(12),
                        topRight: const Radius.circular(12),
                        bottomLeft: Radius.circular(isMe ? 12 : 0),
                        bottomRight: Radius.circular(isMe ? 0 : 12),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          msg['text'],
                          style: TextStyle(color: isMe ? Colors.white : Colors.black87),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _formatTimestamp(timestamp),
                              style: TextStyle(
                                fontSize: 10,
                                color: isMe ? Colors.white70 : Colors.black54,
                              ),
                            ),
                            if (isMe) ...[
                              const SizedBox(width: 4),
                              Icon(
                                read ? Icons.done_all : Icons.done,
                                size: 18, // más grande para que se vea
                                color: read ? Colors.blue : Colors.white, // contraste máximo
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              color: Colors.white.withOpacity(0.05),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: inputController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context)!.typeMessage,
                        hintStyle: const TextStyle(color: Colors.white70),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.15),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 6),
                  CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: _send,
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
