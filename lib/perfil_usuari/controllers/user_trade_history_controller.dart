import 'package:flutter/material.dart';
import '../entities/user_product.dart';
import '../services/user_trade_history_service.dart';

/// Controlador para gestionar el historial de trades del usuario
class UserTradeHistoryController extends ChangeNotifier {
  final UserTradeHistoryService _service;

  UserTradeHistoryController(this._service);

  bool _isLoading = false;
  String? _error;
  List<UserProduct> _completedTrades = [];
  List<UserProduct> _pendingTrades = [];
  List<UserProduct> _cancelledTrades = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<UserProduct> get completedTrades => _completedTrades;
  List<UserProduct> get pendingTrades => _pendingTrades;
  List<UserProduct> get cancelledTrades => _cancelledTrades;

  /// Carga todos los trades del usuario
  Future<void> loadTradeHistory() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Cargar todos los tipos de trades en paralelo
      final results = await Future.wait([
        _service.getCompletedTrades(),
        _service.getPendingTrades(),
        _service.getCancelledTrades(),
      ]);

      _completedTrades = results[0];
      _pendingTrades = results[1];
      _cancelledTrades = results[2];

      print('DEBUG [UserTradeHistoryController]: Loaded trades:');
      print('  - Completed: ${_completedTrades.length}');
      print('  - Pending: ${_pendingTrades.length}');
      print('  - Cancelled: ${_cancelledTrades.length}');
    } catch (e) {
      _error = e.toString();
      print('DEBUG [UserTradeHistoryController]: Error loading trades: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Recarga el historial de trades
  Future<void> refresh() async {
    await loadTradeHistory();
  }
}
