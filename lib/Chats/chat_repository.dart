import 'chat.dart';

abstract class ChatRepository {
  /// Devuelve el chat 1:1 entre dos usuarios si existe
  Future<Chat?> getChatBetween(String userAId, String userBId);

  /// Crear un chat entre dos usuarios
  Future<Chat> createChat({
    required String myUserId,
    required String otherUserId,
  });

  /// Enviar un mensaje dentro de un chat existente
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String text,
  });

  /// Obtener un chat por ID
  Future<Chat> getChatById(String chatId);
}
