import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const EcoMapApp());
}

class EcoMapApp extends StatelessWidget {
  const EcoMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoMap',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.montserratTextTheme(),
      ),
      home: const StartScreen(),
    );
  }
}

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Colors
    const Color backgroundColor = Color(0xFF38A83F); // fons verd del primer codi
    const Color lightGreen = Color(0xFFA5D6A7); // botó clar
    const Color darkGreen = Color(0xFF1B5E20); // botó fosc

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2), // espai superior

            // Nom EcoMap
            Center(
              child: Text(
                'EcoMap',
                style: GoogleFonts.montserrat(
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Botons centrals
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 220,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: lightGreen,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      textStyle: GoogleFonts.montserrat(fontSize: 18),
                    ),
                    child: const Text("Inicia sessió"),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: 220,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      textStyle: GoogleFonts.montserrat(fontSize: 18),
                    ),
                    child: const Text("Registra't"),
                  ),
                ),
              ],
            ),

            const Spacer(flex: 3), // espai central que empeny el botó final cap a sota

            // Botó inferior
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white70,
                ),
                child: Text(
                  "Continua sense iniciar sessió",
                  style: GoogleFonts.montserrat(
                    color: Colors.white70,
                    fontSize: 16,
                    decoration: TextDecoration.none, // sense subratllat
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
