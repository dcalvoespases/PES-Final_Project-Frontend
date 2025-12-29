import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_current_points.dart';
import '../../domain/usecases/get_transaction_history.dart';
import 'ecopoints_event.dart';
import 'ecopoints_state.dart';

class EcoPointsBloc extends Bloc<EcoPointsEvent, EcoPointsState> {
  final GetCurrentPoints getCurrentPoints;
  final GetTransactionHistory getTransactionHistory;

  EcoPointsBloc({
    required this.getCurrentPoints,
    required this.getTransactionHistory,
  }) : super(EcoPointsInitial()) {
    on<LoadCurrentPoints>(_onLoadCurrentPoints);
    on<LoadTransactionHistory>(_onLoadTransactionHistory);
  }

  Future<void> _onLoadCurrentPoints(
    LoadCurrentPoints event,
    Emitter<EcoPointsState> emit,
  ) async {
    emit(EcoPointsLoading());

    final result = await getCurrentPoints(NoParams());

    result.fold(
      (failure) => emit(EcoPointsError(failure.message)),
      (points) => emit(EcoPointsLoaded(points)),
    );
  }

  Future<void> _onLoadTransactionHistory(
    LoadTransactionHistory event,
    Emitter<EcoPointsState> emit,
  ) async {
    emit(EcoPointsLoading());

    final result = await getTransactionHistory(NoParams());

    result.fold(
      (failure) => emit(EcoPointsError(failure.message)),
      (transactions) => emit(TransactionHistoryLoaded(transactions)),
    );
  }
}
