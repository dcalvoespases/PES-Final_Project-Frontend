import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/ecopoint_action.dart';
import '../../domain/usecases/get_current_points.dart';
import '../../domain/usecases/get_transaction_history.dart';
import '../../domain/usecases/submit_action.dart';
import 'ecopoints_event.dart';
import 'ecopoints_state.dart';

class EcoPointsBloc extends Bloc<EcoPointsEvent, EcoPointsState> {
  final GetCurrentPoints getCurrentPoints;
  final GetTransactionHistory getTransactionHistory;
  final SubmitActionUseCase submitAction;

  EcoPointsBloc({
    required this.getCurrentPoints,
    required this.getTransactionHistory,
    required this.submitAction,
  }) : super(EcoPointsInitial()) {
    on<LoadCurrentPoints>(_onLoadCurrentPoints);
    on<LoadTransactionHistory>(_onLoadTransactionHistory);
    on<SubmitAction>(_onSubmitAction);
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

  Future<void> _onSubmitAction(
    SubmitAction event,
    Emitter<EcoPointsState> emit,
  ) async {
    emit(ActionSubmitting());

    final action = EcoPointAction(
      type: event.type,
      description: event.description,
      location: event.location,
      date: event.date,
      imageUrl: event.imageUrl,
    );

    final result = await submitAction(SubmitActionParams(action));

    result.fold(
      (failure) => emit(EcoPointsError(failure.message)),
      (_) => emit(const ActionSubmitted('Acción enviada correctamente. Será validada pronto.')),
    );
  }
}
