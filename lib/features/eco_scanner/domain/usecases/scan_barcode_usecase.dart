import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/scan_result.dart';
import '../repositories/scanner_repository.dart';

/// UseCase para escanear un código de barras
class ScanBarcodeUseCase implements UseCase<ScanResult, NoParams> {
  final ScannerRepository repository;

  ScanBarcodeUseCase(this.repository);

  @override
  Future<Either<Failure, ScanResult>> call(NoParams params) async {
    return await repository.scanBarcode();
  }
}
