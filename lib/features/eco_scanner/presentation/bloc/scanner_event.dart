import 'package:equatable/equatable.dart';

/// Eventos del Scanner BLoC
abstract class ScannerEvent extends Equatable {
  const ScannerEvent();

  @override
  List<Object?> get props => [];
}

/// Iniciar escaneo de código de barras
class StartScanRequested extends ScannerEvent {
  const StartScanRequested();
}

/// Obtener información de producto por código de barras
class GetProductInfoRequested extends ScannerEvent {
  final String barcode;

  const GetProductInfoRequested({required this.barcode});

  @override
  List<Object?> get props => [barcode];
}

/// Cargar historial de escaneos
class LoadScanHistoryRequested extends ScannerEvent {
  const LoadScanHistoryRequested();
}

/// Limpiar historial de escaneos
class ClearScanHistoryRequested extends ScannerEvent {
  const ClearScanHistoryRequested();
}

/// Resetear estado del scanner
class ResetScannerRequested extends ScannerEvent {
  const ResetScannerRequested();
}
