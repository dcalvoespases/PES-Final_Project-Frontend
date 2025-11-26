import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_product_info_usecase.dart';
import '../../domain/usecases/save_scan_history_usecase.dart';
import '../../domain/usecases/scan_barcode_usecase.dart';
import 'scanner_event.dart';
import 'scanner_state.dart';

/// BLoC para gestionar el estado del scanner
class ScannerBloc extends Bloc<ScannerEvent, ScannerState> {
  final ScanBarcodeUseCase scanBarcodeUseCase;
  final GetProductInfoUseCase getProductInfoUseCase;
  final SaveScanHistoryUseCase saveScanHistoryUseCase;

  ScannerBloc({
    required this.scanBarcodeUseCase,
    required this.getProductInfoUseCase,
    required this.saveScanHistoryUseCase,
  }) : super(const ScannerInitial()) {
    on<StartScanRequested>(_onStartScanRequested);
    on<GetProductInfoRequested>(_onGetProductInfoRequested);
    on<ResetScannerRequested>(_onResetScannerRequested);
  }

  /// Manejar inicio de escaneo
  Future<void> _onStartScanRequested(
    StartScanRequested event,
    Emitter<ScannerState> emit,
  ) async {
    // TODO: Implementar cuando esté el scanner real
    emit(const ScannerError(message: 'Funcionalidad pendiente de implementación'));
  }

  /// Manejar obtención de información del producto
  Future<void> _onGetProductInfoRequested(
    GetProductInfoRequested event,
    Emitter<ScannerState> emit,
  ) async {
    // TODO: Implementar cuando el backend esté listo
    emit(const ScannerError(message: 'Backend pendiente de implementación'));
  }

  /// Resetear estado del scanner
  void _onResetScannerRequested(
    ResetScannerRequested event,
    Emitter<ScannerState> emit,
  ) {
    emit(const ScannerInitial());
  }
}
