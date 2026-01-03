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

    _socket = io.io(url, io.OptionBuilder()
      .setTransports(['websocket'])
      .setAuth({'token': token})
      .enableAutoConnect()
      .build());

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
