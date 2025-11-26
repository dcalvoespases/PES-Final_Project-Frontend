import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peskaos_front/features/authentication/presentation/pages/login_page.dart';
import 'package:peskaos_front/features/authentication/presentation/pages/register_page.dart';
import 'package:peskaos_front/nav_bar.dart';

class NoLogProfileScreen extends StatefulWidget {
  const NoLogProfileScreen({super.key});

  @override
  State<NoLogProfileScreen> createState() => _NoLogProfileScreenState();
}

class _NoLogProfileScreenState extends State<NoLogProfileScreen> {
  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFF38A83F);
    const Color darkGreen = Color(0xFF1B5E20);

    return Scaffold(
      backgroundColor: backgroundColor,
      bottomNavigationBar: const NavBar(currentScreen: 'profile'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: darkGreen.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: Colors.white,
                  size: 50,
                ),
              ),
              const SizedBox(height: 30),
              Text('Perfil', style: GoogleFonts.montserrat(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              const SizedBox(height: 20),
              Text('Para obtener todas las funcionalidades debes iniciar sesión', style: GoogleFonts.montserrat(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: darkGreen, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 3),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.login, size: 20), const SizedBox(width: 8), Text('Inicia sesión', style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold))]),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterScreen()));
                  },
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white, width: 2), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: Text('Regístrate aquí', style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
