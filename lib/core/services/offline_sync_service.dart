import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../../Chats/chat_service.dart';

class OfflineSyncService {
  static Database? _db;
  static StreamSubscription<List<ConnectivityResult>>? _subscription;

  static Future<void> initialize() async {
    _db = await openDatabase(
      join(await getDatabasesPath(), 'offline_chats.db'),
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE pending_messages(id INTEGER PRIMARY KEY AUTOINCREMENT, chatId TEXT, content TEXT, media TEXT, senderId TEXT, receiverId TEXT, timestamp TEXT)',
        );
      },
      version: 1,
    );

    // Escuchar cambios de conectividad
    _subscription = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      if (results.any((r) => r != ConnectivityResult.none)) {
        _syncPendingMessages();
      }
    });
  }

  static Future<void> queueMessage({
    required String chatId,
    required String content,
    required String senderId,
    required String receiverId,
    List<String>? media,
  }) async {
    await _db?.insert('pending_messages', {
      'chatId': chatId,
      'content': content,
      'media': json.encode(media ?? []),
      'senderId': senderId,
      'receiverId': receiverId,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  static Future<void> _syncPendingMessages() async {
    if (_db == null) return;

    final List<Map<String, dynamic>> pending = await _db!.query('pending_messages');
    if (pending.isEmpty) return;

    for (var msg in pending) {
      try {
        await ChatService.sendMessage(
          msg['chatId'],
          msg['content'],
          msg['senderId'],
          msg['receiverId'],
          mediaUrls: List<String>.from(json.decode(msg['media'])),
        );
        // Si se envía con éxito, eliminar de la cola
        await _db!.delete('pending_messages', where: 'id = ?', whereArgs: [msg['id']]);
      } catch (e) {
        // Si falla (ej. el servidor sigue caído), se queda en la cola para el próximo intento
        break; 
      }
    }
  }

  static void dispose() {
    _subscription?.cancel();
  }
}
