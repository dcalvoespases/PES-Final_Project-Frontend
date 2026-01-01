import 'package:flutter/material.dart';
import '../services/user_actions_service.dart';

class UserActionsController extends ChangeNotifier {
  final UserActionsService service;

  bool isLoading = false;
  String? error;

  UserActionsController({required this.service});

  Future<void> reportUser({
    required String userId,
    required String reason,
    String? description,
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      await service.reportUser(
        userId: userId,
        reason: reason,
        description: description,
      );
    } catch (e) {
      error = _mapError(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _mapError(Object error) {
    final msg = error.toString();

    if (msg.contains('400')) {
      return 'Motivo inválido o descripción obligatoria.';
    }
    if (msg.contains('404')) {
      return 'Usuario no encontrado.';
    }
    if (msg.contains('401')) {
      return 'Sesión no válida. Vuelve a iniciar sesión.';
    }
    if (msg.contains('internet')) {
      return 'Sin conexión a internet.';
    }

    return 'No se pudo enviar el reporte. Inténtalo más tarde.';
  }
}
