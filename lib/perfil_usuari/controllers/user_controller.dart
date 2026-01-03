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
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      user = await userService.getPublicUserById(userId);
    } catch (e) {
      error = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }
}
