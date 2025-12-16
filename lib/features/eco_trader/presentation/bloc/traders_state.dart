/// =============================================================================
/// PRESENTATION LAYER: States
/// =============================================================================
/// Estados para gestión de usuarios traders
/// =============================================================================
library;

import 'package:equatable/equatable.dart';
import '../../domain/entities/trader_user.dart';

abstract class TradersState extends Equatable {
  const TradersState();

  @override
  List<Object?> get props => [];
}

class TradersInitial extends TradersState {}

class TradersLoading extends TradersState {}

class TradersLoaded extends TradersState {
  final List<TraderUser> traders;
  final bool isSearchResult;

  const TradersLoaded(
    this.traders, {
    this.isSearchResult = false,
  });

  @override
  List<Object?> get props => [traders, isSearchResult];
}

class TradersError extends TradersState {
  final String message;

  const TradersError(this.message);

  @override
  List<Object?> get props => [message];
}
