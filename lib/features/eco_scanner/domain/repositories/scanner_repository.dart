import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/product_info.dart';
import '../entities/scan_result.dart';

/// Contrato del repositorio de escaneo
abstract class ScannerRepository {
  /// Escanear un código de barras usando la cámara
  Future<Either<Failure, ScanResult>> scanBarcode();

  /// Obtener información de un producto por su código de barras
  Future<Either<Failure, ProductInfo>> getProductInfo(String barcode);

  /// Guardar historial de escaneos
  Future<Either<Failure, void>> saveScanHistory(ScanResult scanResult);

  /// Obtener historial de escaneos
  Future<Either<Failure, List<ScanResult>>> getScanHistory();

  /// Limpiar historial de escaneos
  Future<Either<Failure, void>> clearScanHistory();
}
