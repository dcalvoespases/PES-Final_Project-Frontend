import 'package:socket_io_client/socket_io_client.dart' as io;
import '../services/chat_service.dart';

class SocketIOClient {
  io.Socket? _socket;
  final List<Function(Map<String, dynamic>)> _messageListeners = [];

  Future<void> connect(String url) async {
    if (_socket != null && _socket!.connected) return;

    _socket = io.io(url, io.OptionBuilder()
      .setTransports(['websocket'])
      .disableAutoConnect()
      .build());

    _socket!.onConnect((_) {
      print('Connected to socket');
    });

    _socket!.on('message', (data) {
      for (var listener in _messageListeners) {
        listener(Map<String, dynamic>.from(data));
      }
    });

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
}
