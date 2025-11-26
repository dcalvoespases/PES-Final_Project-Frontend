import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/error/exceptions.dart';
import '../models/scan_result_model.dart';

/// Contrato del data source local
abstract class ScannerLocalDataSource {
  /// Guardar resultado de escaneo en el historial
  Future<void> cacheScanResult(ScanResultModel scanResult);

  /// Obtener historial de escaneos
  Future<List<ScanResultModel>> getCachedScanHistory();

  /// Limpiar historial
  Future<void> clearCache();
}

const String SCAN_HISTORY_KEY = 'SCAN_HISTORY';

/// Implementación del data source local
class ScannerLocalDataSourceImpl implements ScannerLocalDataSource {
  final SharedPreferences sharedPreferences;

  ScannerLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> cacheScanResult(ScanResultModel scanResult) async {
    // TODO: Implementar en futuro sprint
    throw UnimplementedError();
  }

  @override
  Future<List<ScanResultModel>> getCachedScanHistory() async {
    // TODO: Implementar en futuro sprint
    throw UnimplementedError();
  }

  @override
  Future<void> clearCache() async {
    // TODO: Implementar en futuro sprint
    throw UnimplementedError();
  }
}
