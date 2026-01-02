import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../../Chats/services/chat_service.dart';
import '../../../Chats/entities/user.dart';

class OfflineSyncService {
  static Database? _db;
  static StreamSubscription<List<ConnectivityResult>>? _subscription;

  static Future<void> initialize() async {
    _db = await openDatabase(
      join(await getDatabasesPath(), 'offline_chats.db'),
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE pending_messages(id INTEGER PRIMARY KEY AUTOINCREMENT, chatId TEXT, content TEXT, media TEXT, senderId TEXT, receiverId TEXT, timestamp TEXT)',
        );
        await db.execute(
          'CREATE TABLE cached_chats(id TEXT PRIMARY KEY, data TEXT, updatedAt TEXT)',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'CREATE TABLE cached_chats(id TEXT PRIMARY KEY, data TEXT, updatedAt TEXT)',
          );
        }
      },
      version: 2,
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

    print('DEBUG: Sincronizando ${pending.length} mensajes pendientes...');
    int syncedCount = 0;

    for (var msg in pending) {
      try {
        await ChatService.sendMessage(
          msg['chatId'],
          msg['content'],
          User(id: msg['senderId'], username: ''),
          User(id: msg['receiverId'], username: ''),
          media: List<String>.from(json.decode(msg['media'])),
        );
        // Si se envía con éxito, eliminar de la cola
        await _db!.delete('pending_messages', where: 'id = ?', whereArgs: [msg['id']]);
        syncedCount++;
      } catch (e) {
        print('DEBUG: Error sincronizando mensaje: $e');
        // Si falla (ej. el servidor sigue caído), se queda en la cola para el próximo intento
        break; 
      }
    }

    if (syncedCount > 0) {
      print('DEBUG: $syncedCount mensajes sincronizados con éxito');
    }
  }

  static void dispose() {
    _subscription?.cancel();
  }

  // ========== CACHÉ DE CHATS ==========

  static Future<void> saveChatsToCache(List<Map<String, dynamic>> chatsJson) async {
    if (_db == null) return;
    final batch = _db!.batch();
    
    // Limpiar caché antigua (opcional, o podrías hacer upsert)
    batch.delete('cached_chats');
    
    for (var chat in chatsJson) {
      final id = (chat['chat_id'] ?? chat['id'] ?? '').toString();
      if (id.isNotEmpty) {
        batch.insert('cached_chats', {
          'id': id,
          'data': json.encode(chat),
          'updatedAt': DateTime.now().toIso8601String(),
        });
      }
    }
    await batch.commit(noResult: true);
  }

  static Future<List<Map<String, dynamic>>> getCachedChats() async {
    if (_db == null) return [];
    final List<Map<String, dynamic>> maps = await _db!.query('cached_chats', orderBy: 'updatedAt DESC');
    return maps.map((m) => json.decode(m['data']) as Map<String, dynamic>).toList();
  }
}
