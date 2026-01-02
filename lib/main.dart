import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

import 'package:peskaos_front/Chats/services/chat_service.dart';
import 'package:peskaos_front/Chats/controllers/chats_controller.dart';
import 'package:peskaos_front/Chats/entities/user.dart' as chat_user;
import 'package:peskaos_front/Chats/chat_settings.dart';
import 'core/di/injection_container.dart' as di;
import 'core/services/notification_service.dart';
import 'core/services/offline_sync_service.dart';
import 'core/services/connectivity_controller.dart';
import 'core/utils/snackbar_service.dart';
import 'features/authentication/data/datasources/auth_local_data_source.dart';
import 'features/authentication/presentation/bloc/auth_bloc.dart';
import 'features/authentication/presentation/bloc/auth_event.dart';
import 'features/authentication/presentation/bloc/auth_state.dart';
import 'features/authentication/presentation/pages/welcome_page.dart';
import 'features/eco_trader/presentation/bloc/traders_bloc.dart';
//BLoC imports
import 'features/profile/presentation/bloc/profile_bloc.dart';
import 'l10n/app_localizations.dart';
import 'locale_controller.dart';
import 'session_manager.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Aquí se pueden manejar datos en segundo plano si es necesario
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  
  await dotenv.load(fileName: '.env');
  await di.init();

  // Cargar locale guardado (si existe) antes de arrancar la app
  await LocaleController.loadLocale();
  await ChatSettings.load();

  // Inicializar ChatService si hay token guardado
  final localDataSource = di.sl<AuthLocalDataSource>();
  final tokenModel = await localDataSource.getCachedToken();
  if (tokenModel != null) {
    ChatService.setToken(tokenModel.token);
  }

  // Inicializar servicios de notificaciones y sincronización offline
  await NotificationService.initialize(navigatorKey);
  await OfflineSyncService.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => di.sl<AuthBloc>()..add(CheckAuthStatusRequested()),
        ),
        BlocProvider<ProfileBloc>(create: (context) => di.sl<ProfileBloc>()),
        BlocProvider<TradersBloc>(create: (context) => di.sl<TradersBloc>()),
      ],
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<ChatsController>(
            create: (_) => ChatsController(),
          ),
          ChangeNotifierProvider<ConnectivityController>(
            create: (_) => ConnectivityController(),
          ),
        ],
        child: ValueListenableBuilder<Locale>(
          valueListenable: LocaleController.localeNotifier,
          builder: (context, locale, __) {
            return BlocConsumer<AuthBloc, AuthState>(
              listener: (context, state) async {
                if (state is Authenticated) {
                  // Sincronizar sesión legacy
                  SessionManager.login();

                  // Actualizar ChatService y ChatsController al loguearse
                  final token = await di.sl<AuthLocalDataSource>().getCachedToken();
                  if (token != null) {
                    ChatService.setToken(token.token);
                    
                    // Registrar token de notificaciones al loguearse
                    final fcmToken = await NotificationService.getToken();
                    if (fcmToken != null) {
                      await ChatService.registerFcmToken(fcmToken);
                    }
                  }

                  final chatUser = chat_user.User(
                    id: state.user.uid,
                    username: state.user.username,
                    name: state.user.name,
                    email: state.user.email,
                  );
                  context.read<ChatsController>().updateCurrentUser(chatUser);
                } else if (state is Unauthenticated) {
                  // Sincronizar sesión legacy
                  SessionManager.logout();
                  ChatService.disconnect();
                }
              },
              builder: (context, state) {
                // Si ya estamos autenticados al montar el widget, asegurarnos de que el controlador tenga el usuario
                if (state is Authenticated && context.read<ChatsController>().currentUser == null) {
                  final chatUser = chat_user.User(
                    id: state.user.uid,
                    username: state.user.username,
                    name: state.user.name,
                    email: state.user.email,
                  );
                  // Usamos addPostFrameCallback para evitar errores de "setState() or markNeedsBuild() called during build"
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    context.read<ChatsController>().updateCurrentUser(chatUser);
                  });
                }

                return MaterialApp(
                  title: 'EcoMap',
                  navigatorKey: navigatorKey,
                  scaffoldMessengerKey: SnackbarService.messengerKey,
                  debugShowCheckedModeBanner: false,
                  localizationsDelegates: AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  locale: locale, // Locale dinámico desde LocaleController

                  theme: ThemeData(
                    primarySwatch: Colors.green,
                    useMaterial3: true,
                  ),
                  builder: (context, child) {
                    return Stack(
                      children: [
                        child!,
                        Consumer<ConnectivityController>(
                          builder: (context, connectivity, _) {
                            if (connectivity.isOnline) return const SizedBox.shrink();
                            return Positioned(
                              top: MediaQuery.of(context).padding.top,
                              left: 0,
                              right: 0,
                              child: Material(
                                color: Colors.red[700],
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.wifi_off, color: Colors.white, size: 16),
                                      SizedBox(width: 8),
                                      Text(
                                        'Sin conexión a Internet',
                                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                  home: const WelcomeScreen(),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
