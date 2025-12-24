import 'package:equatable/equatable.dart';
import '../../domain/entities/ecopoint_transaction.dart';

abstract class EcoPointsState extends Equatable {
  const EcoPointsState();

  @override
  List<Object> get props => [];
}

class EcoPointsInitial extends EcoPointsState {}

class EcoPointsLoading extends EcoPointsState {}

class EcoPointsLoaded extends EcoPointsState {
  final int currentPoints;

  const EcoPointsLoaded(this.currentPoints);

  @override
  List<Object> get props => [currentPoints];
}

class TransactionHistoryLoaded extends EcoPointsState {
  final List<EcoPointTransaction> transactions;

  const TransactionHistoryLoaded(this.transactions);

  @override
  List<Object> get props => [transactions];
}

class EcoPointsError extends EcoPointsState {
  final String message;

  const EcoPointsError(this.message);

  @override
  List<Object> get props => [message];
}

class ActionSubmitting extends EcoPointsState {}

class ActionSubmitted extends EcoPointsState {
  final String message;

  const ActionSubmitted(this.message);

  @override
  List<Object> get props => [message];
}
