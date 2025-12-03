// socket_io_client.dart
import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketIOClient {
  late IO.Socket socket;

  void connect(String baseUrl, String jwtToken, {Function? onNewMessage}) {
    socket = IO.io(
      baseUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': jwtToken})
          .build(),
    );

    socket.onConnect((_) {
      print('🔌 Socket conectado');
    });

    socket.onDisconnect((_) => print('🔌 Socket desconectado'));
    socket.onConnectError((err) => print('⚠️ Error socket: $err'));

    // Evento de mensaje nuevo
    if (onNewMessage != null) {
      socket.on('new_message', (payload) => onNewMessage(payload));
    }
  }

  void emitMessageReceived(String messageId) {
    socket.emit('message_received', {'message_id': messageId});
  }

  void disconnect() {
    socket.disconnect();
  }
}
