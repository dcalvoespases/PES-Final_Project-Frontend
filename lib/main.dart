import 'dart:async';
import 'dart:ui';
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
import 'features/rewards/presentation/bloc/rewards_bloc.dart';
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
  
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Flutter Error: ${details.exception}');
    debugPrint('Stack trace: ${details.stack}');
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Unhandled error: $error');
    debugPrint('Stack trace: $stack');
    return true; // Indica que el error fue manejado
  };
  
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
          create: (context) =>
              di.sl<AuthBloc>()..add(CheckAuthStatusRequested()),
        ),
        BlocProvider<ProfileBloc>(create: (context) => di.sl<ProfileBloc>()),
        BlocProvider<TradersBloc>(create: (context) => di.sl<TradersBloc>()),
        BlocProvider<RewardsBloc>(create: (context) => di.sl<RewardsBloc>()),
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
                  final token = await di
                      .sl<AuthLocalDataSource>()
                      .getCachedToken();
                  if (token != null) {
                    ChatService.setToken(token.token);
                    
                    // Sincronizar token con SessionManager para compatibilidad
                    print('🔵 [main.dart] Sincronizando token con SessionManager...');
                    print('   Token: ${token.token.substring(0, 30)}...');
                    await SessionManager.saveToken(token.token);
                    print('✅ Token sincronizado con SessionManager en main.dart');
                    
                    // Verificar que se guardó correctamente
                    final verifyToken = await SessionManager.getToken();
                    if (verifyToken != null) {
                      print('✅ Verificación en main.dart: Token recuperado correctamente');
                    } else {
                      print('❌ Verificación en main.dart: No se pudo recuperar el token');
                    }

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
                if (state is Authenticated &&
                    context.read<ChatsController>().currentUser == null) {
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
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  locale: locale, // Locale dinámico desde LocaleController

                  theme: ThemeData(
                    primarySwatch: Colors.green,
                    useMaterial3: true,
                  ),
                  builder: (context, child) {
                    return Stack(
                      children: [child!, const ConnectivityBanner()],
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

class ConnectivityBanner extends StatefulWidget {
  const ConnectivityBanner({super.key});

  @override
  State<ConnectivityBanner> createState() => _ConnectivityBannerState();
}

class _ConnectivityBannerState extends State<ConnectivityBanner> {
  bool _isVisible = false;
  Timer? _hideTimer;
  bool _wasOffline = false;
  bool _isShowingOnline = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _showBanner(bool isOnline) {
    setState(() {
      _isVisible = true;
      _isShowingOnline = isOnline;
    });

    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() => _isVisible = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityController>().isOnline;

    // Detectar cambio de online -> offline
    if (!isOnline && !_wasOffline) {
      _wasOffline = true;
      _showBanner(false);
    }
    // Detectar cambio de offline -> online
    else if (isOnline && _wasOffline) {
      _wasOffline = false;
      _showBanner(true);
    }

    if (!_isVisible) return const SizedBox.shrink();

    final Color backgroundColor = _isShowingOnline
        ? Colors.green[700]!
        : Colors.red[700]!;
    final String message = _isShowingOnline
        ? 'Conexión restablecida'
        : 'Sin conexión a Internet';
    final IconData icon = _isShowingOnline ? Icons.wifi : Icons.wifi_off;

    return Positioned(
      top: MediaQuery.of(context).padding.top,
      left: 0,
      right: 0,
      child: Material(
        color: backgroundColor,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
