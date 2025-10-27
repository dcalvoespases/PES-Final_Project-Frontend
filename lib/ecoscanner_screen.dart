import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'nav_bar.dart'; // ⬅️ Importa tu clase NavBar
import 'l10n/app_localizations.dart';

class EcoScannerScreen extends StatelessWidget {
  const EcoScannerScreen({super.key});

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
              AppLocalizations.of(context)!.scannerTitle,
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
      body: Center(
        child: Text(
            AppLocalizations.of(context)!.scannerPlaceholder,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 20),
        ),
      ),

      // 🟩 Barra de navegación común
      bottomNavigationBar: const NavBar(currentScreen: 'scanner'),
    );
  }
}
