import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../Chats/services/chat_service.dart';
import '../../Chats/entities/user.dart';
import '../../Chats/entities/chat.dart';
import '../utils/snackbar_service.dart';

class OfflineSyncService {
  static Database? _db;
  static StreamSubscription<List<ConnectivityResult>>? _subscription;
  static final StreamController<String> _syncController = StreamController<String>.broadcast();
  static Stream<String> get syncStream => _syncController.stream;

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

  static Future<void> deleteQueuedMessage(String chatId, String content) async {
    await _db?.delete('pending_messages', 
      where: 'chatId = ? AND content = ?', 
      whereArgs: [chatId, content]
    );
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
      // Si el chat está abierto actualmente, dejamos que el ChatController lo gestione
      // para evitar duplicados y asegurar una actualización de UI inmediata.
      if (ChatService.activeChatId == msg['chatId']) {
        continue;
      }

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
        _syncController.add(msg['chatId']);
        syncedCount++;
      } catch (e) {
        print('DEBUG: Error sincronizando mensaje: $e');
        // Si falla (ej. el servidor sigue caído), se queda en la cola para el próximo intento
        break; 
      }
    }

    if (syncedCount > 0) {
      print('DEBUG: $syncedCount mensajes sincronizados con éxito');
      SnackbarService.showNotification(
        title: 'Sincronización completada',
        message: 'Se han enviado $syncedCount mensajes pendientes.',
      );
    }
  }

  static void dispose() {
    _subscription?.cancel();
  }

  // ========== CACHÉ DE CHATS ==========

  static Future<void> saveChatsToCache(List<Chat> chats) async {
    if (_db == null) return;
    final batch = _db!.batch();
    
    // Limpiar caché antigua
    batch.delete('cached_chats');
    
    for (var chat in chats) {
      batch.insert('cached_chats', {
        'id': chat.id,
        'data': json.encode(chat.toJson()),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    }
    await batch.commit(noResult: true);
  }

  static Future<List<dynamic>> getCachedChatsRaw() async {
    if (_db == null) return [];
    final List<Map<String, dynamic>> maps = await _db!.query('cached_chats', orderBy: 'updatedAt DESC');
    return maps.map((m) => json.decode(m['data'])).toList();
  }

  // Helper para el controlador
  static Future<List<Chat>> getCachedChats(User currentUser) async {
    final raw = await getCachedChatsRaw();
    return raw.map((json) => Chat.fromJson(Map<String, dynamic>.from(json), currentUser)).toList();
  }
}
