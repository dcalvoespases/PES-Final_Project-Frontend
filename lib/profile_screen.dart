import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peskaos_front/home.dart';
import 'session_manager.dart';
import 'l10n/app_localizations.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFF38A83F);
    const Color darkGreen = Color(0xFF1B5E20);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔝 Cabecera con flecha y título
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const HomeScreen()),
                        (route) => false,
                      );
                    },
                  ),
                  Text(
                    AppLocalizations.of(context)!.profile,
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white, size: 28),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(AppLocalizations.of(context)!.editSoon)),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // 👤 Nombre y foto
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.fullName,
                        style: GoogleFonts.montserrat(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '@nomusuari',
                        style: GoogleFonts.montserrat(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, color: Color(0xFF38A83F), size: 40),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // 📧 Email
              Row(
                children: [
                  const Icon(Icons.email_outlined, color: Colors.white),
                  const SizedBox(width: 12),
                  Text(
                    'usuari@ecomap.com',
                    style: GoogleFonts.montserrat(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 📍 Localització
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, color: Colors.white),
                  const SizedBox(width: 12),
                  Text(
                    'Barcelona, Espanya',
                    style: GoogleFonts.montserrat(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),

              const Spacer(),

              // 🚪 Botón cerrar sesión
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    await SessionManager.logout(); // 🔒 intentar cerrar sesión

                    // Comprobar que el logout haya cambiado el estado
                    if (SessionManager.isLoggedIn) {
                      // Mostrar error con el mismo formato que en RecoverScreen
                      await showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) {
                          return Dialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFA92626),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.error_outline, color: Colors.white),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'S\'ha produït un error tancant la sessió. Si us plau, torna-ho a intentar.',
                                          style: GoogleFonts.montserrat(
                                            color: Colors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    width: double.infinity,
                                    child: TextButton.icon(
                                      onPressed: () async {
                                        // Reintentar logout
                                        SessionManager.logout();
                                        // Si ahora está desconectado, cerrar diálogo y continuar con el flujo de cierre
                                        if (!SessionManager.isLoggedIn) {
                                          Navigator.of(context).pop();
                                          // mostrar diálogo de sesión cerrada y navegar
                                          await showDialog(
                                            context: context,
                                            barrierDismissible: false,
                                            builder: (BuildContext context) {
                                              return AlertDialog(
                                                title: const Text('Sessió tancada'),
                                                content: const Text('La vostra sessió s\'ha tancat correctament.'),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () {
                                                      Navigator.of(context).pop();
                                                    },
                                                    child: const Text('Ok'),
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                          Navigator.pushAndRemoveUntil(
                                            context,
                                            MaterialPageRoute(builder: (context) => const EcoMapApp()),
                                            (route) => false,
                                          );
                                        } else {
                                          // Si continúa fallando, mostrar un pequeño mensaje
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('No s\'ha pogut tancar la sessió. Torna-ho a intentar.')),
                                          );
                                        }
                                      },
                                      icon: const Icon(Icons.refresh, color: Colors.white, size: 18),
                                      label: Text(
                                        'Reintentar',
                                        style: GoogleFonts.montserrat(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      style: TextButton.styleFrom(
                                        backgroundColor: Colors.white.withOpacity(0.2),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                      return;
                    } else {

                    // Si todo fue bien, mostrar diálogo de sesión cerrada
                    await showDialog(
                      context: context,
                      barrierDismissible: false, // No se puede cerrar tocando fuera
                      builder: (BuildContext context) {
                        return AlertDialog(
                          backgroundColor: const Color(0xFF38A83F), // Fondo verde armonizado
                              title: Text(
                                AppLocalizations.of(context)!.logout,
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                              content: Text(
                                AppLocalizations.of(context)!.confirmLogout,
                                style: TextStyle(color: Colors.white),
                              ),
                          actionsAlignment: MainAxisAlignment.spaceBetween,
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop(false); // No cerrar sesión
                              },
                              child: Text(
                                AppLocalizations.of(context)!.cancel,
                                style: TextStyle(color: Colors.white70),
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color.fromARGB(255, 7, 110, 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: () {
                                Navigator.of(context).pop(true); // Confirmar cierre
                              },
                              child: Text(AppLocalizations.of(context)!.confirmLogoutYes),
                            ),
                          ],
                        );
                      },
                    );
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const EcoMapApp()),
                      (route) => false,
                    );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: GoogleFonts.montserrat(fontSize: 18),
                  ),
                  child: Text(AppLocalizations.of(context)!.logoutButton),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
