import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/scan_result.dart';
import '../repositories/scanner_repository.dart';

/// UseCase para guardar historial de escaneos
class SaveScanHistoryUseCase implements UseCase<void, SaveScanHistoryParams> {
  final ScannerRepository repository;

  SaveScanHistoryUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(SaveScanHistoryParams params) async {
    return await repository.saveScanHistory(params.scanResult);
  }
}

/// Parámetros para guardar historial
class SaveScanHistoryParams extends Equatable {
  final ScanResult scanResult;

  const SaveScanHistoryParams({required this.scanResult});

  @override
  List<Object?> get props => [scanResult];
}
