import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home.dart';
import 'ecotrader_screen.dart';
import 'ecoscanner_screen.dart';
import 'profile_screen.dart';
import 'session_manager.dart';
import 'main.dart';

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFF38A83F);
    const Color bottomBarColor = Color(0xFF2E7D32);

    final List<Map<String, String>> fakeChats = [
      {
        'name': 'Marta',
        'message': 'De acuerdo!!',
        'image': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTBBL0wZkKc0BaJDo3kDOlmjU5BFLMpCh4D9A&s',
      },
      {
        'name': 'Carlos',
        'message': 'Perfee',
        'image': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTJM1dUaoL8kqjZ5zfUhacQHIMF41uP1psAKQ&s',
      },
      {
        'name': 'Ainhoa',
        'message': 'Quedamos mañana entonces',
        'image': 'https://i.pravatar.cc/150?img=3',
      },
      {
        'name': 'EcoMarket',
        'message': 'Descuento del 10% en productos orgánicos 🥕',
        'image': 'https://i.pravatar.cc/150?img=4',
      },
      {
        'name': 'Dani',
        'message': 'Te ha gustado la pieza?',
        'image': 'https://i.pravatar.cc/150?img=5',
      },
      {
        'name': 'Oscar',
        'message': 'Me ha encantado la botella!!',
        'image': 'https://i.pravatar.cc/150?img=6',
      },
      {
        'name': 'Martina',
        'message': 'Al final no pude ir porque tenía médico',
        'image': 'https://i.pravatar.cc/150?img=7',
      },
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // 🔝 Cabecera
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 24),
                  Text(
                    'EcoChats',
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      // Aquí podrías poner una función de búsqueda de chats
                    },
                    icon: const Icon(Icons.search, color: Colors.white, size: 28),
                  ),
                ],
              ),
            ),

            // 💬 Lista de chats con scroll
            Padding(
              padding: const EdgeInsets.only(top: 70, bottom: 70),
              child: ListView.builder(
                itemCount: fakeChats.length,
                itemBuilder: (context, index) {
                  final chat = fakeChats[index];
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(chat['image']!),
                        radius: 26,
                      ),
                      title: Text(
                        chat['name']!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      subtitle: Text(
                        chat['message']!,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      onTap: () {
                        // Aquí puedes navegar a la conversación individual si lo deseas
                      },
                    ),
                  );
                },
              ),
            ),

            // 🔽 Barra inferior de navegación
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: bottomBarColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(18),
                    topRight: Radius.circular(18),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      offset: const Offset(0, -2),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Escaner
                    IconButton(
                      icon: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 28),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const EcoScannerScreen()),
                        );
                      },
                    ),

                    // Marketplace
                    IconButton(
                      icon: const Icon(Icons.storefront, color: Colors.white, size: 28),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const EcoTraderScreen()),
                        );
                      },
                    ),

                    // Mapa (más grande)
                    IconButton(
                      icon: const Icon(Icons.map, color: Colors.white, size: 40),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const HomeScreen()),
                        );
                      },
                    ),

                    // Chats (actual)
                    IconButton(
                      icon: const Icon(Icons.chat_bubble, color: Colors.white, size: 32),
                      onPressed: () {},
                    ),

                    // Perfil
                    IconButton(
                      icon: const Icon(Icons.person_outline, color: Colors.white, size: 28),
                      onPressed: () {
                        if (SessionManager.isLoggedIn) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const ProfileScreen()),
                          );
                        } else {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const EcoMapApp()),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
