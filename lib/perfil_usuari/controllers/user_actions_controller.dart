import 'package:flutter/material.dart';
import '../services/user_actions_service.dart';

class UserActionsController extends ChangeNotifier {
  final UserActionsService service;

  bool isLoading = false;
  String? error;

  UserActionsController({required this.service});

  /// Reportar a un usuario
  Future<void> reportUser(String userId, String reason) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      await service.reportUser(userId, reason);
    } catch (e) {
      error = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  /// Bloquear a un usuario
  Future<void> blockUser(String userId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      await service.blockUser(userId);
    } catch (e) {
      error = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }
}
