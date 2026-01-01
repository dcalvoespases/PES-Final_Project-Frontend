import 'package:flutter/material.dart';
import '../services/user_actions_service.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';

class UserActionsController extends ChangeNotifier {
  final UserActionsService service;

  bool isLoading = false;
  String? error;

  UserActionsController({required this.service});

  // ===== REPORT =====
  Future<void> reportUser({
    required String userId,
    required String reason,
    String? description,
    required AppLocalizations l10n,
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
      error = _mapReportError(e, l10n);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ===== BLOCK =====
  Future<void> blockUser({
    required String userId,
    required AppLocalizations l10n,
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      await service.blockUser(userId: userId);
    } catch (e) {
      error = _mapBlockError(e, l10n);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ===== MAPEO DE ERRORES =====
  String _mapReportError(Object e, AppLocalizations l10n) {
    final msg = e.toString();
    if (msg.contains('400')) return l10n.reportInvalidData;
    if (msg.contains('404')) return l10n.reportUserNotFound;
    if (msg.contains('401')) return l10n.sessionInvalid;
    return l10n.genericReportError;
  }

  String _mapBlockError(Object e, AppLocalizations l10n) {
    final msg = e.toString();
    if (msg.contains('400')) return l10n.blockSelfError;
    if (msg.contains('404')) return l10n.blockUserNotFound;
    if (msg.contains('409')) return l10n.blockAlreadyBlocked;
    if (msg.contains('401')) return l10n.sessionInvalid;
    return l10n.genericBlockError;
  }
}
