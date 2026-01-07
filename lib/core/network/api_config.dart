import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  static String get baseUrl {
    // 1. Prioridad: IP específica en el .env (para móvil físico o producción)
    final String? envIp = dotenv.env['apiIP'];
    
    if (envIp != null && envIp.isNotEmpty) {
      // Si ya es una URL completa (contiene http), la usamos tal cual
      if (envIp.startsWith('http')) {
        return envIp;
      }
      
      // Si es solo una IP/Host, añadimos el puerto
      final String? port = dotenv.env['apiIPPort'];
      
      // Si es un dominio (contiene puntos) y no es una IP local, asumimos HTTPS si no hay puerto
      if (envIp.contains('.') && 
          !envIp.startsWith('10.0.2.2') && 
          !envIp.startsWith('192.168.') && 
          !envIp.startsWith('127.0.0.1')) {
        if (port == null || port.isEmpty || port == '443') {
          return 'https://$envIp';
        }
        return 'http://$envIp:$port';
      }

      final String finalPort = port ?? '3001';
      return 'http://$envIp:$finalPort';
    }

    final String port = dotenv.env['apiIPPort'] ?? '3001';
    
    // 2. Si es Web, siempre usamos localhost
    if (kIsWeb) {
      return 'http://localhost:$port';
    }

    // 3. Fallback para Emuladores
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:$port'; 
    }
    
    // iOS Simulator o Desktop
    return 'http://localhost:$port';
  }

  static String get apiUsers => '$baseUrl/api/users';
  static String get apiChats => '$baseUrl/api/chats';
  static String get apiRecyclingPoints => '$baseUrl/api/recycling-points';
  static String get apiPublications => '$baseUrl/api/publications';
  
  /// URL para WebSockets (Socket.IO)
  /// Normalmente apunta a la raíz del servidor
  static String get socketUrl => baseUrl;
}
