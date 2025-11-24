import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'firebase_options.dart';
import 'core/di/injection_container.dart' as di;
import 'features/authentication/presentation/bloc/auth_bloc.dart';
import 'features/authentication/presentation/pages/welcome_page.dart';
import 'l10n/app_localizations.dart';
import 'locale_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  await dotenv.load(fileName: ".env");
  await di.init();

  // Cargar locale guardado (si existe) antes de arrancar la app
  await LocaleController.loadLocale();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<AuthBloc>(),
      child: ValueListenableBuilder<Locale>(
        valueListenable: LocaleController.localeNotifier,
        builder: (context, locale, __) {
          return MaterialApp(
            title: 'EcoMap',
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale, // Locale dinámico desde LocaleController

            theme: ThemeData(
              primarySwatch: Colors.green,
              useMaterial3: true,
            ),
            home: const WelcomeScreen(),
          );
        },
      ),
    );
  }
}
