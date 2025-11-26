import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/product_info.dart';
import '../../domain/entities/scan_result.dart';
import '../../domain/repositories/scanner_repository.dart';
import '../datasources/scanner_local_data_source.dart';
import '../datasources/scanner_remote_data_source.dart';
import '../models/scan_result_model.dart';

/// Implementación del repositorio de escaneo
class ScannerRepositoryImpl implements ScannerRepository {
  final ScannerRemoteDataSource remoteDataSource;
  final ScannerLocalDataSource localDataSource;

  ScannerRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, ScanResult>> scanBarcode() async {
    // TODO: Implementar escaneo real en futuro sprint
    return const Left(
      ValidationFailure('Funcionalidad de escaneo pendiente de implementación'),
    );
  }

  @override
  Future<Either<Failure, ProductInfo>> getProductInfo(String barcode) async {
    // TODO: Implementar cuando el backend esté listo
    return const Left(
      ServerFailure('Endpoint de backend pendiente de implementación'),
    );
  }

  @override
  Future<Either<Failure, void>> saveScanHistory(ScanResult scanResult) async {
    // TODO: Implementar en futuro sprint
    return const Left(
      CacheFailure('Funcionalidad pendiente de implementación'),
    );
  }

  @override
  Future<Either<Failure, List<ScanResult>>> getScanHistory() async {
    // TODO: Implementar en futuro sprint
    return const Right([]);
  }

  @override
  Future<Either<Failure, void>> clearScanHistory() async {
    // TODO: Implementar en futuro sprint
    return const Right(null);
  }
}
