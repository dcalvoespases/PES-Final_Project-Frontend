import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peskaos_front/core/usecases/usecase.dart';
import 'package:peskaos_front/features/authentication/data/datasources/auth_local_data_source.dart';
import 'package:peskaos_front/features/rewards/domain/usecases/get_bought_rewards_usecase.dart';
import '../../domain/entities/ecopoint_transaction.dart';
import '../../domain/usecases/get_current_points.dart';
import '../../domain/usecases/get_transaction_history.dart';
import 'ecopoints_event.dart';
import 'ecopoints_state.dart';

class EcoPointsBloc extends Bloc<EcoPointsEvent, EcoPointsState> {
  final GetCurrentPoints getCurrentPoints;
  final GetTransactionHistory getTransactionHistory;
  final GetBoughtRewardsUseCase getBoughtRewards;
  final AuthLocalDataSource authLocalDataSource;

  EcoPointsBloc({
    required this.getCurrentPoints,
    required this.getTransactionHistory,
    required this.getBoughtRewards,
    required this.authLocalDataSource,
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

    // 1. Obtener puntos actuales (para mantener el estado en la pantalla principal)
    final pointsResult = await getCurrentPoints(NoParams());
    int currentPoints = 0;
    pointsResult.fold((_) => null, (p) => currentPoints = p);

    // 2. Obtener historial de transacciones
    final historyResult = await getTransactionHistory(NoParams());

    historyResult.fold(
      (failure) => emit(EcoPointsError(failure.message)),
      (transactions) {
        // Ordenar por fecha (descendente)
        final sortedTransactions = List<EcoPointTransaction>.from(transactions);
        sortedTransactions.sort((a, b) => b.date.compareTo(a.date));

        emit(TransactionHistoryLoaded(sortedTransactions, currentPoints));
      },
    );
  }
}
