import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:dartz/dartz.dart';
import '../../domain/entities/waste_detection_response.dart';
import '../../domain/usecases/detect_waste.dart';
import '../../../../core/error/failures.dart';

part 'detect_event.dart';
part 'detect_state.dart';

class DetectBloc extends Bloc<DetectEvent, DetectState> {
  final DetectWaste detectWaste;

  DetectBloc({required this.detectWaste}) : super(DetectInitial()) {
    on<DetectRequested>(_onDetectRequested);
  }

  FutureOr<void> _onDetectRequested(DetectRequested event, Emitter<DetectState> emit) async {
    emit(DetectLoading());
    final bytesLen = event.imageBytes.length;
    final filename = event.filename ?? 'unknown';
    debugPrint('[DetectBloc] Received DetectRequested (bytes=$bytesLen, filename=$filename)');
    try {
      final Either<Failure, WasteDetectionResponse> result = await detectWaste(event.imageBytes);
      result.fold(
        (failure) {
          debugPrint('[DetectBloc] Detect failed: ${failure.message}');
          emit(DetectFailure(failure.message));
        },
        (data) {
          emit(DetectSuccess(data));
        },
      );
    } catch (e, st) {
      debugPrint('[DetectBloc] Unexpected error during detect: $e\n$st');
      emit(DetectFailure('Unexpected error: ${e.toString()}'));
    }
  }
}
