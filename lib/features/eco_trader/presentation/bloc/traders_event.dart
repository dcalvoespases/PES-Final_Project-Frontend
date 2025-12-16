/// =============================================================================
/// PRESENTATION LAYER: Events
/// =============================================================================
/// Eventos para gestión de usuarios traders
/// =============================================================================
library;

import 'package:equatable/equatable.dart';

abstract class TradersEvent extends Equatable {
  const TradersEvent();

  @override
  List<Object?> get props => [];
}

class LoadTraders extends TradersEvent {
  const LoadTraders();
}

class SearchTraders extends TradersEvent {
  final String query;

  const SearchTraders(this.query);

  @override
  List<Object?> get props => [query];
}

class ClearSearch extends TradersEvent {
  const ClearSearch();
}
