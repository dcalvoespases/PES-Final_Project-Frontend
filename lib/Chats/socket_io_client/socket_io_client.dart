import 'package:socket_io_client/socket_io_client.dart' as io;
import '../services/chat_service.dart';
import '../../session_manager.dart';

class SocketIOClient {
  static final SocketIOClient _instance = SocketIOClient._internal();
  factory SocketIOClient() => _instance;
  SocketIOClient._internal();

  io.Socket? _socket;
  final List<Function(Map<String, dynamic>)> _messageListeners = [];

  Future<void> connect(String url) async {
    if (_socket != null && _socket!.connected) return;

    final token = await SessionManager.getToken();

    // Enviar el token tanto en auth como en headers para mayor compatibilidad
    final opts = io.OptionBuilder()
      .setTransports(['websocket'])
      // Algunos servidores esperan Authorization dentro de auth; otros esperan 'token'
      .setAuth({'Authorization': token != null ? 'Bearer ' + token : '', 'token': token})
      // Pasar también como query para backends que leen desde la URL
      .setQuery({'token': token ?? ''})
      .setExtraHeaders({'Authorization': token != null ? 'Bearer ' + token : ''})
      .enableAutoConnect()
      .build();

    _socket = io.io(url, opts);

    _socket!.onConnect((_) {
      print('Connected to socket with ID: ${_socket!.id}');
    });

    _socket!.onAny((event, data) {
      print('SOCKET EVENT: $event | DATA: $data');
    });

    _socket!.on('message', (data) {
      for (var listener in _messageListeners) {
        listener(Map<String, dynamic>.from(data));
      }
    });

    _socket!.on('new_message', (data) {
      for (var listener in _messageListeners) {
        listener(Map<String, dynamic>.from(data));
      }
    });

    _socket!.on('messages_read', (data) {
      for (var listener in _messageListeners) {
        listener({'type': 'messages_read', ...Map<String, dynamic>.from(data)});
      }
    });

    _socket!.on('message_status_updated', (data) {
      for (var listener in _messageListeners) {
        listener({'type': 'message_status_updated', ...Map<String, dynamic>.from(data)});
      }
    });

    _socket!.onDisconnect((_) => print('Disconnected from socket'));
    _socket!.onConnectError((err) => print('Socket connection error: $err'));

    _socket!.connect();
  }

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }

  void addMessageListener(Function(Map<String, dynamic>) listener) {
    _messageListeners.add(listener);
  }

  void removeMessageListener(Function(Map<String, dynamic>) listener) {
    _messageListeners.remove(listener);
  }

  void emitMessageReceived(String messageId) {
    _socket?.emit('message_received', {'messageId': messageId});
  }

  void on(String event, Function(dynamic) handler) {
    _socket?.on(event, handler);
  }

  void off(String event) {
    _socket?.off(event);
  }
}
