import 'package:equatable/equatable.dart';
import '../../domain/entities/product_info.dart';
import '../../domain/entities/scan_result.dart';

/// Estados del Scanner BLoC
abstract class ScannerState extends Equatable {
  const ScannerState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial
class ScannerInitial extends ScannerState {
  const ScannerInitial();
}

/// Escaneando código de barras
class ScannerScanning extends ScannerState {
  const ScannerScanning();
}

/// Código escaneado exitosamente
class ScannerScanSuccess extends ScannerState {
  final ScanResult scanResult;

  const ScannerScanSuccess({required this.scanResult});

  @override
  List<Object?> get props => [scanResult];
}

/// Cargando información del producto
class ScannerLoadingProductInfo extends ScannerState {
  final String barcode;

  const ScannerLoadingProductInfo({required this.barcode});

  @override
  List<Object?> get props => [barcode];
}

/// Información del producto cargada
class ScannerProductInfoLoaded extends ScannerState {
  final ProductInfo productInfo;

  const ScannerProductInfoLoaded({required this.productInfo});

  @override
  List<Object?> get props => [productInfo];
}

/// Cargando historial
class ScannerLoadingHistory extends ScannerState {
  const ScannerLoadingHistory();
}

/// Historial cargado
class ScannerHistoryLoaded extends ScannerState {
  final List<ScanResult> history;

  const ScannerHistoryLoaded({required this.history});

  @override
  List<Object?> get props => [history];
}

/// Historial limpiado
class ScannerHistoryCleared extends ScannerState {
  const ScannerHistoryCleared();
}

/// Error
class ScannerError extends ScannerState {
  final String message;

  const ScannerError({required this.message});

  @override
  List<Object?> get props => [message];
}
