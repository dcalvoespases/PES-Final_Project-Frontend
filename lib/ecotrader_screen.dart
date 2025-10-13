import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'ecoscanner_screen.dart';
import 'chats_screen.dart';
import 'session_manager.dart';
import 'profile_screen.dart';
import 'main.dart';

class EcoTraderScreen extends StatefulWidget {
  const EcoTraderScreen({super.key});

  @override
  State<EcoTraderScreen> createState() => _EcoTraderScreenState();
}

class _EcoTraderScreenState extends State<EcoTraderScreen> {
  int _selectedIndex = 1; // Índice del marketplace (EcoTrader)

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;

    switch (index) {
      case 0:
        // Escaneo de producto
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const EcoScannerScreen()),
        );
        break;
      case 1:
        // Ya estamos en EcoTrader
        break;
      case 2:
        // Ir al mapa (pantalla Home)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
        break;
      case 3:
        // Chats
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ChatsScreen()),
        );
        break;
      case 4:
        // Perfil (puede ir al login o al perfil si ya ha iniciado sesión)
        if (SessionManager.isLoggedIn) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProfileScreen()),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const EcoMapApp()),
          );
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFF38A83F);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Center(
          child: Text(
            'EcoTrader',
            style: GoogleFonts.montserrat(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              // Acción de búsqueda (más adelante)
            },
          ),
        ],
      ),
      body: const Center(
        child: Text(
          'Benvingut a EcoTrader!',
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.green[800],
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
              onPressed: () => _onItemTapped(0),
            ),
            IconButton(
              icon: Icon(
                Icons.storefront,
                color: _selectedIndex == 1 ? Colors.white : Colors.white70,
                size: _selectedIndex == 1 ? 34 : 28,
              ),
              onPressed: () => _onItemTapped(1),
            ),
            IconButton(
              icon: Icon(
                Icons.map,
                color: _selectedIndex == 2 ? Colors.white : Colors.white70,
                size: _selectedIndex == 2 ? 34 : 28,
              ),
              onPressed: () => _onItemTapped(2),
            ),
            IconButton(
              icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
              onPressed: () => _onItemTapped(3),
            ),
            IconButton(
              icon: const Icon(Icons.person_outline, color: Colors.white),
              onPressed: () => _onItemTapped(4),
            ),
          ],
        ),
      ),
    );
  }
}
