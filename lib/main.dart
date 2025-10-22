import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'locale_controller.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'home.dart';
import 'app_localizations.dart';
import 'register_screen.dart';
import 'login_screen.dart';
import 'package:google_sign_in/google_sign_in.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocaleController.loadLocale();
  runApp(const EcoMapApp());
}

class EcoMapApp extends StatelessWidget {
  const EcoMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: LocaleController.localeNotifier,
      builder: (context, locale, child) {
        return MaterialApp(
          locale: locale,
          title: 'EcoMap',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            textTheme: GoogleFonts.montserratTextTheme(),
          ),
          supportedLocales: const [Locale('es'), Locale('ca'), Locale('en')],
          localizationsDelegates: [
            GlobalWidgetsLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const InitialScreen(),
        );
      },
    );
  }
}

// ---------------- PANTALLA INICIAL ----------------
class InitialScreen extends StatelessWidget {
  const InitialScreen({super.key});

  @override
  Widget build(BuildContext context) {
  const Color backgroundColor = Color(0xFF38A83F);
  const Color darkGreen = Color(0xFF1B5E20);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(height: 10), // espacio superior
              Center(
                child: Text(
                  AppLocalizations.t('app_title'),
                  style: GoogleFonts.montserrat(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Column(
                children: [
                  // 🔹 Botón de iniciar sesión
                  Center(
                    child: SizedBox(
                      width: 320,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const LoginScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color.fromARGB(255, 83, 205, 89),
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: GoogleFonts.montserrat(fontSize: 18),
                        ),
                        child: Text(AppLocalizations.t('login')),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 🔹 Botón de registro
                  Center(
                    child: SizedBox(
                      width: 320,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const RegisterScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: darkGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: GoogleFonts.montserrat(fontSize: 18),
                        ),
                        child: Text(AppLocalizations.t('register')),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 🌐 Botón de Google
                  Center(
                    child: SizedBox(
                      width: 320,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final GoogleSignIn googleSignIn = GoogleSignIn();
                          try {
                            await googleSignIn.signIn();
                          } catch (error) {
                            print(
                                'Error al iniciar Google Sign-In: $error');
                          }
                        },
                        icon: Image.asset(
                          'assets/images/google_logo.png',
                          height: 24,
                          width: 24,
                        ),
                        label: Text(
                          AppLocalizations.t('continue_with_google'),
                          style: GoogleFonts.montserrat(
                            color: Colors.black87,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color.fromARGB(255, 136, 255, 164),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // 🔹 Continuar sin iniciar sesión
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                  );
                },
                child: Text(
                  AppLocalizations.t('continue_without_login'),
                  style: GoogleFonts.montserrat(
                    color: Colors.white,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
