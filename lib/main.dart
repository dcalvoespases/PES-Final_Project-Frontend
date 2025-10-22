import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'locale_controller.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'home.dart';
import 'register_screen.dart';
import 'login_screen.dart';
import 'session_manager.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import 'recover_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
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
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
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
              const SizedBox(height: 100), // espacio superior
              Center(
                child: Text(
                  AppLocalizations.of(context)!.appTitle,
                  style: GoogleFonts.montserrat(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 50),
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
                        child: Text(AppLocalizations.of(context)!.login),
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
                        child: Text(AppLocalizations.of(context)!.register),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 🔄 Botón de recuperar contraseña
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute( builder: (context) => const RecoverScreen()),
                      );
                    },
                    style: ButtonStyle(
                      overlayColor: MaterialStateProperty.all(
                        Colors.transparent,
                      ),
                    ),
                    child: RichText(
                      text: TextSpan(
                        text: AppLocalizations.of(context)!.recoverPassword,
                        style: GoogleFonts.montserrat(
                          color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 80),

                  Text(
                    AppLocalizations.of(context)!.orSignInWith,
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                
                  const SizedBox(height: 8),

                  // 🌐 Botón de Google
                  Center(
                    child: SizedBox(
                      width: 180,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () async {
                          await entrarConGoogle();
                          if (FirebaseAuth.instance.currentUser != null) {
                            final response = await SessionManager.sendToken(await FirebaseAuth.instance.currentUser?.getIdToken());

                            if (response.statusCode == 200) {
                              print('Token enviado correctamente');
                            } else {
                              print('Error al enviar token: ${response.body}');
                            }
                        
                            SessionManager.login();
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (context) => const HomeScreen()),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Has cancelado el inicio de sesión con Google"),
                                backgroundColor: Colors.orange,
                                duration: Duration(seconds: 2),
                                )
                            );
                          }
                        },
                        icon: Image.asset(
                          'assets/images/google_logo.png',
                          height: 24,
                          width: 24,
                        ),
                        label: Text(
                          AppLocalizations.of(context)!.continueWithGoogle,
                          style: GoogleFonts.montserrat(
                            color: Colors.black87,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white, // o el color que prefieras
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // 🔹 Continuar sin iniciar sesión
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                  );
                },
                child: Text(
                  AppLocalizations.of(context)!.continueWithoutLogin,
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

Future<UserCredential?> entrarConGoogle() async {
  try {
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) throw FirebaseAuthException(
      code: 'CANCELLED', message: 'Inicio de sesión cancelado por el usuario');
    final GoogleSignInAuthentication? googleAuth = await googleUser?.authentication;
    final credentials = GoogleAuthProvider.credential(
    accessToken: googleAuth?.accessToken,
    idToken: googleAuth?.idToken
  );
  return await FirebaseAuth.instance.signInWithCredential(credentials);
  } on FirebaseAuthException catch (e) {
    // Errores específicos de Firebase
    print('Error de Firebase: ${e.message}');
    return null;
  } catch (e) {
    // Otros errores (red, permisos, etc.)
    print('Error inesperado: $e');
    return null;
  }
}