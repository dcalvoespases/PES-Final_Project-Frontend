import 'package:flutter/material.dart';
import '../entities/user.dart';
import '../services/user_service.dart';

class UserController extends ChangeNotifier {
  final UserService userService;

  UserController(this.userService);

  User? user;
  bool isLoading = false;
  String? error;

  Future<void> loadUser(String userId) async {
    print('DEBUG [UserController]: Loading user $userId');
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      user = await userService.getPublicUserById(userId);
      print('DEBUG [UserController]: User loaded successfully: ${user?.name} ${user?.surname}');
      
      // Si el usuario tiene campos vacíos, intentar obtener más info desde trades
      if ((user?.name == userId || user?.name?.isEmpty == true) && 
          (user?.surname?.isEmpty == true)) {
        print('DEBUG [UserController]: User info is minimal, trying to get more data from trades');
        try {
          final enrichedUser = await userService.getUserFromTrades(userId);
          if (enrichedUser.name != userId) {
            user = enrichedUser;
            print('DEBUG [UserController]: User enriched from trades: ${user?.name} ${user?.surname}');
          }
        } catch (e) {
          print('DEBUG [UserController]: Could not enrich user from trades: $e');
        }
      }
    } catch (e) {
      error = e.toString();
      print('DEBUG [UserController]: Error loading user: $error');
    }

    isLoading = false;
    notifyListeners();
  }
}
