import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

import 'Chats/chat_service.dart';
import 'Chats/chats_controller.dart';
import 'Chats/user.dart' as chat_user;
import 'core/di/injection_container.dart' as di;
import 'core/services/notification_service.dart';
import 'core/services/offline_sync_service.dart';
import 'core/utils/snackbar_service.dart';
import 'features/authentication/data/datasources/auth_local_data_source.dart';
import 'features/authentication/presentation/bloc/auth_bloc.dart';
import 'features/authentication/presentation/bloc/auth_state.dart';
import 'features/authentication/presentation/pages/welcome_page.dart';
import 'features/eco_trader/presentation/bloc/traders_bloc.dart';
//BLoC imports
import 'features/profile/presentation/bloc/profile_bloc.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'locale_controller.dart';

import 'Chats/chats_controller.dart';
import 'Chats/user.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  await dotenv.load(fileName: '.env');
  await di.init();

  // Cargar locale guardado (si existe) antes de arrancar la app
  await LocaleController.loadLocale();

  // Inicializar servicios de notificaciones y sincronización offline
  await NotificationService.initialize(navigatorKey);
  await OfflineSyncService.initialize();

  // Inicializar ChatService si hay token guardado
  final localDataSource = di.sl<AuthLocalDataSource>();
  final tokenModel = await localDataSource.getCachedToken();
  if (tokenModel != null) {
    ChatService.setToken(tokenModel.token);
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (context) => di.sl<AuthBloc>()),
        BlocProvider<ProfileBloc>(create: (context) => di.sl<ProfileBloc>()),
        BlocProvider<TradersBloc>(create: (context) => di.sl<TradersBloc>()),
      ],
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<ChatsController>(
            create: (_) => ChatsController(currentUser: User(id: '1', username: 'me')), // pon tu user actual
          ),
        ],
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
      ),
    );
  }
}
