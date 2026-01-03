import 'package:peskaos_front/Chats/entities/chat.dart';
import 'package:peskaos_front/Chats/chat_repository.dart';

import '../entities/product.dart';

class CreateChatIfNotExistsUseCase {
  final ChatRepository repository;

  CreateChatIfNotExistsUseCase(this.repository);

  /// Devuelve chat + mensaje prellenado
  Future<ChatWithPrefill> call({
    required Product product,
    required String myUserId,
    required String prefillMessage, // Mensaje traducido para prellenar
  }) async {
    final String sellerId = product.traderId;

    // 1️⃣ Verificar si ya existe un chat entre comprador y vendedor
    final Chat? existingChat = await repository.getChatBetween(myUserId, sellerId);

    // 2️⃣ Si no existe, crear el chat
    final Chat chat = existingChat ??
        await repository.createChat(
          myUserId: myUserId,
          otherUserId: sellerId,
        );

    // 3️⃣ Retornar chat + mensaje prellenado (no se envía)
    return ChatWithPrefill(
      chat: chat,
      prefillMessage: prefillMessage,
    );
  }
}

/// Clase auxiliar para devolver chat y mensaje prellenado
class ChatWithPrefill {
  final Chat chat;
  final String prefillMessage;

  ChatWithPrefill({
    required this.chat,
    required this.prefillMessage,
  });
}
