import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'locale_controller.dart';

// Dependency Injection
import 'core/di/injection_container.dart' as di;

// Authentication
import 'features/authentication/presentation/bloc/auth_bloc.dart';
import 'features/authentication/presentation/bloc/auth_state.dart';
import 'features/authentication/presentation/pages/login_page.dart';

// Home
import 'Home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Cargar variables de entorno
  await dotenv.load(fileName: ".env");

  // ✅ CARGAR LOCALE GUARDADO (ANTES DE runApp)
  await LocaleController.loadLocale();

  // Inicializar Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Inicializar Dependency Injection
  await di.init();

  runApp(const EcoMapApp());
}

class EcoMapApp extends StatelessWidget {
  const EcoMapApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Authentication BLoC
        BlocProvider(
            create: (_) => di.sl<AuthBloc>(),
        ),
      ],
      // ✅ USAR ValueListenableBuilder PARA ESCUCHAR CAMBIOS DE LOCALE
      child: ValueListenableBuilder<Locale>(
        valueListenable: LocaleController.localeNotifier,
        builder: (context, locale, child) {
          return MaterialApp(
            title: 'EcoMap',
            debugShowCheckedModeBanner: false,
            
            // Localización
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('es', ''),
              Locale('ca', ''),
              Locale('en', ''),
            ],
            // ✅ USAR EL LOCALE DEL ValueNotifier
            locale: locale,
            
            // Primera pantalla al iniciar la app: Login
            home: const LoginPage(),
          );
        },
      ),
    );
  }
}

/// Widget que maneja la navegación según el estado de autenticación
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        // Loading inicial
        if (state is AuthInitial || state is AuthLoading) {
          return const SplashScreen();
        }

        // Usuario autenticado
        if (state is Authenticated) {
          return const HomeScreen();
        }

        // Usuario no autenticado
        if (state is Unauthenticated || state is AuthError) {
          return const LoginPage();
        }

        // Default: mostrar splash
        return const SplashScreen();
      },
    );
  }
}

/// Pantalla de carga mientras se verifica autenticación
class SplashScreen extends StatelessWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF38A83F),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Image.asset(
              'assets/logo.png',
              width: 150,
              height: 150,
              errorBuilder: (context, error, stackTrace) {
                // Si no encuentra el logo, mostrar un icono
                return const Icon(
                  Icons.eco,
                  size: 150,
                  color: Colors.white,
                );
              },
            ),
            const SizedBox(height: 32),
            // Loading indicator
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
            const SizedBox(height: 16),
            const Text(
              'Carregant...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
