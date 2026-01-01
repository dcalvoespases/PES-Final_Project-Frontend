import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../../session_manager.dart';

typedef MessageCallback = void Function(Map<String, dynamic> payload);

class SocketIOClient {
  static final SocketIOClient _instance = SocketIOClient._internal();
  factory SocketIOClient() => _instance;
  SocketIOClient._internal();

  IO.Socket? _socket;
  final List<MessageCallback> _messageListeners = [];

  bool get isConnected => _socket?.connected ?? false;

  Future<void> connect(String baseUrl) async {
    final token = await SessionManager.getToken();

    _socket?.disconnect();

    _socket = IO.io(
      baseUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .enableForceNew()
          .setExtraHeaders({'Authorization': 'Bearer $token'})
          .build(),
    );

    _socket!
      ..onConnect((_) {})
      ..onDisconnect((_) {})
      ..onConnectError((_) {})
      ..onError((_) {})
      ..on('new_message', (payload) {
        if (payload is Map) {
          final mapPayload = Map<String, dynamic>.from(payload);
          for (var listener in _messageListeners) {
            listener(mapPayload);
          }
        }
      });

    _socket!.connect();
  }

  void addMessageListener(MessageCallback callback) {
    if (!_messageListeners.contains(callback)) {
      _messageListeners.add(callback);
    }
  }

  void removeMessageListener(MessageCallback callback) {
    _messageListeners.remove(callback);
  }

  void emitMessageReceived(String messageId) {
    if (_socket?.connected ?? false) {
      _socket!.emit('message_received', {'message_id': messageId});
    }
  }

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
    _messageListeners.clear();
  }
}
