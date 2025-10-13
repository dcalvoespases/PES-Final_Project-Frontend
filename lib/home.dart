import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'nav_bar.dart'; // ⬅️ Importamos la barra de navegación común

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFF38A83F);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false, // ❌ Sin flecha atrás
        title: Center(
          child: Text(
            'EcoMap',
            style: GoogleFonts.montserrat(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              // 🔍 Acción de búsqueda (opcional)
            },
            icon: const Icon(Icons.search, color: Colors.white, size: 28),
          ),
        ],
      ),

      // 🗺️ Contenido principal del mapa
      body: const Center(
        child: Icon(
          Icons.map,
          size: 180,
          color: Colors.white54,
        ),
      ),

      // 🟩 Barra de navegación reutilizable
      bottomNavigationBar: const NavBar(currentScreen: 'home'),
    );
  }
}
