import 'package:flutter/material.dart';
import 'home.dart';
import 'ecotrader_screen.dart';
import 'ecoscanner_screen.dart';
import 'chats_screen.dart';
import 'profile_screen.dart';
import 'session_manager.dart';
import 'main.dart';

class NavBar extends StatelessWidget {
  final String currentScreen;

  const NavBar({super.key, required this.currentScreen});

  @override
  Widget build(BuildContext context) {
    const Color BarColor = Color(0xFF2E7D32);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: BarColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            offset: const Offset(0, -2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Escáner
          IconButton(
            icon: Icon(
              Icons.qr_code_scanner,
              color: currentScreen == 'scanner' ? Colors.yellow : Colors.white,
              size: 28,
            ),
            onPressed: () {
              if (currentScreen != 'scanner') {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const EcoScannerScreen()),
                );
              }
            },
          ),

          // Marketplace
          IconButton(
            icon: Icon(
              Icons.storefront,
              color: currentScreen == 'trader' ? Colors.yellow : Colors.white,
              size: 28,
            ),
            onPressed: () {
              if (currentScreen != 'trader') {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const EcoTraderScreen()),
                );
              }
            },
          ),

          // Mapa (más grande)
          IconButton(
            icon: Icon(
              Icons.map,
              color: currentScreen == 'home' ? Colors.yellow : Colors.white,
              size: 40,
            ),
            onPressed: () {
              if (currentScreen != 'home') {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const HomeScreen()),
                );
              }
            },
          ),

          // Chats
          IconButton(
            icon: Icon(
              Icons.chat_bubble_outline,
              color: currentScreen == 'chats' ? Colors.yellow : Colors.white,
              size: 28,
            ),
            onPressed: () {
              if (currentScreen != 'chats') {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const ChatsScreen()),
                );
              }
            },
          ),

          // Perfil
          IconButton(
            icon: Icon(
              Icons.person_outline,
              color: currentScreen == 'profile' ? Colors.yellow : Colors.white,
              size: 28,
            ),
            onPressed: () {
              if (SessionManager.isLoggedIn) {
                if (currentScreen != 'profile') {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const ProfileScreen()),
                  );
                }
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
    );
  }
}
