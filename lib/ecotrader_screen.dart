import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'nav_bar.dart'; // ⬅️ Importamos tu barra inferior común

class EcoTraderScreen extends StatelessWidget {
  const EcoTraderScreen({super.key});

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
              // 🔍 Acción de búsqueda (opcional)
            },
          ),
        ],
      ),
      body: const Center(
        child: Text(
          'Benvingut a EcoTrader!',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
      ),

      // 🟩 Barra de navegación reutilizable
      bottomNavigationBar: const NavBar(currentScreen: 'trader'),
    );
  }
}
