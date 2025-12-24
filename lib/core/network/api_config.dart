import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  static String get baseUrl {
    final String port = dotenv.env['apiIPPort'] ?? '3001';
    
    // 1. Si es Web, siempre usamos localhost
    if (kIsWeb) {
      return 'http://localhost:$port';
    }

    // 2. Prioridad: IP específica en el .env (para móvil físico)
    final String? envIp = dotenv.env['apiIP'];
    if (envIp != null && envIp.isNotEmpty && envIp != '10.0.2.2' && envIp != 'localhost') {
      return 'http://$envIp:$port';
    }

    // 3. Fallback para Emuladores
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:$port'; // IP especial para acceder al host desde el emulador Android
    }
    
    // iOS Simulator o Desktop
    return 'http://localhost:$port';
  }

  static String get apiUsers => '$baseUrl/api/users';
  static String get apiChats => '$baseUrl/api/chats';
  static String get apiRecyclingPoints => '$baseUrl/api/recycling-points';
  static String get apiPublications => '$baseUrl/api/publications';
}
