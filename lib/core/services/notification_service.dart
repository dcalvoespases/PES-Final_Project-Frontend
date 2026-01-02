import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import '../../../Chats/services/chat_service.dart';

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
      _showLocalNotification(message);
    });

    // Escuchar clics en notificaciones (cuando la app está en background)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (message.data['chat_id'] != null) {
        _handleNotificationClick(message.data['chat_id']);
      }
    });

    // Obtener token y registrarlo
    String? token = await _fcm.getToken();
    if (token != null) {
      await ChatService.registerFcmToken(token);
    }

    // Refrescar token si cambia
    _fcm.onTokenRefresh.listen((newToken) {
      ChatService.registerFcmToken(newToken);
    });
  }

  static void _showLocalNotification(RemoteMessage message) {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'chat_messages',
      'Chat Messages',
      importance: Importance.max,
      priority: Priority.high,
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

  static void _handleNotificationClick(String chatId) {
    // Aquí implementaríamos la navegación al chat específico
    // navigatorKey?.currentState?.pushNamed('/chat', arguments: chatId);
    print('Navegando al chat: $chatId');
  }
}
