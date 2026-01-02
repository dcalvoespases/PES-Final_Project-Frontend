import 'entities/chat.dart';
import 'services/chat_service.dart';
import 'entities/user.dart';
import '../session_manager.dart';

class ChatRepository {
  Future<Chat?> getChatBetween(String myUserId, String otherUserId) async {
    final currentUserData = await SessionManager.getUserProfile();
    if (currentUserData.isEmpty) throw Exception('No user logged in');
    final currentUser = User.fromJson(currentUserData);
    return ChatService.getChatBetween(myUserId, otherUserId, currentUser);
  }

  Future<Chat> createChat({required String myUserId, required String otherUserId}) async {
    final currentUserData = await SessionManager.getUserProfile();
    if (currentUserData.isEmpty) throw Exception('No user logged in');
    final currentUser = User.fromJson(currentUserData);
    return ChatService.createChat('', otherUserId, currentUser);
  }
}
