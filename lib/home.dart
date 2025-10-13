import 'package:flutter/material.dart';
import 'session_manager.dart';
import 'register_screen.dart';
import 'profile_screen.dart';
import 'main.dart';
import 'ecotrader_screen.dart';
import 'ecoscanner_screen.dart';
import 'chats_screen.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF38A83F),
      body: SafeArea(
        child: Stack(
          children: [
            // Cabecera con título y lupa
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 24),
                  const Text(
                    'EcoMap',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      // Aquí pondrás la acción de búsqueda
                    },
                    icon: const Icon(Icons.search, color: Colors.white, size: 28),
                  ),
                ],
              ),
            ),

            // Contenido principal (placeholder del mapa)
            const Center(
              child: Icon(
                Icons.map,
                size: 180,
                color: Colors.white54,
              ),
            ),

            // Barra inferior
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32),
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
                    // Escaneo producto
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
                        // Navegar a la pestaña de mapa o centrar mapa
                      },
                    ),

                    // Chats
                    IconButton(
                      icon: const Icon(Icons.chat_bubble_outline, color: Colors.white, size: 28),
                      onPressed: () {
                        // Navegar a chats
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const ChatsScreen()),
                        );
                      },
                    ),

                    // Perfil (comportamiento según sesión)
                    IconButton(
                      icon: const Icon(Icons.person_outline, color: Colors.white, size: 28),
                      onPressed: () async {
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
