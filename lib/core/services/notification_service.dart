import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Chats/services/chat_service.dart';
import '../../Chats/entities/chat.dart';
import '../../Chats/entities/user.dart' as chat_user;
import '../../Chats/controllers/chat_controller.dart';
import '../../Chats/screens/chat_screen.dart';
import '../../../session_manager.dart';
import 'connectivity_controller.dart';

class NotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  static GlobalKey<NavigatorState>? navigatorKey;

  static Future<void> initialize(GlobalKey<NavigatorState> key) async {
    navigatorKey = key;

    // Pedir permisos (iOS/Android 13+)
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Configurar notificaciones locales para Android
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);
    
    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null) {
          _handleNotificationClick(response.payload!);
        }
      },
    );

    // Escuchar mensajes en primer plano
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      // Solo mostrar si no estamos ya en ese chat
      if (ChatService.activeChatId != message.data['chat_id']) {
        _showLocalNotification(message);
      }
    });

    // Escuchar clics en notificaciones (cuando la app está en background)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (message.data['chat_id'] != null) {
        _handleNotificationClick(message.data['chat_id']);
      }
    });

    // Manejar mensaje inicial (cuando la app estaba cerrada)
    RemoteMessage? initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null && initialMessage.data['chat_id'] != null) {
      // Esperar un poco a que la app cargue
      Future.delayed(const Duration(seconds: 1), () {
        _handleNotificationClick(initialMessage.data['chat_id']);
      });
    }

    // Obtener token y registrarlo
    String? token = await _fcm.getToken();
    if (token != null) {
      try {
        await ChatService.registerFcmToken(token);
      } catch (e) {
        debugPrint('NotificationService: No se pudo registrar el token FCM (posiblemente no hay sesión): $e');
      }
    }

    // Refrescar token si cambia
    _fcm.onTokenRefresh.listen((newToken) {
      ChatService.registerFcmToken(newToken).catchError((e) {
        debugPrint('NotificationService: Error al refrescar token FCM: $e');
      });
    });
  }

  static Future<String?> getToken() async {
    return await _fcm.getToken();
  }

  static void _showLocalNotification(RemoteMessage message) {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'chat_messages',
      'Chat Messages',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
    );
    const NotificationDetails details = NotificationDetails(android: androidDetails);

    _localNotifications.show(
      message.hashCode,
      message.notification?.title ?? 'Nuevo mensaje',
      message.notification?.body ?? '',
      details,
      payload: message.data['chat_id'],
    );
  }

  static Future<void> _handleNotificationClick(String chatId) async {
    try {
      // 1. Obtener perfil del usuario actual
      final profileData = await SessionManager.getUserProfile();
      final currentUser = chat_user.User.fromJson(profileData);

      // 2. Obtener el chat completo
      final chat = await ChatService.getChatById(chatId, currentUser);

      // 3. Navegar al chat
      final context = navigatorKey?.currentContext;
      if (context == null) return;

      navigatorKey?.currentState?.push(
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => ChatController(
              chat: chat,
              currentUser: currentUser,
              connectivity: context.read<ConnectivityController>(),
            ),
            child: ChatScreen(chat: chat),
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error al manejar clic en notificación: $e');
    }
  }
}
