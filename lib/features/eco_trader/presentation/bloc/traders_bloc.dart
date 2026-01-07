/// =============================================================================
/// PRESENTATION LAYER: BLoC
/// =============================================================================
/// BLoC para gestión de usuarios traders
/// =============================================================================
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_traders_usecase.dart';
import '../../domain/usecases/search_traders_usecase.dart';
import 'traders_event.dart';
import 'traders_state.dart';

class TradersBloc extends Bloc<TradersEvent, TradersState> {
  final GetTradersUseCase getTradersUseCase;
  final SearchTradersUseCase searchTradersUseCase;

  TradersBloc({
    required this.getTradersUseCase,
    required this.searchTradersUseCase,
  }) : super(TradersInitial()) {
    on<LoadTraders>(_onLoadTraders);
    on<SearchTraders>(_onSearchTraders);
    on<ClearSearch>(_onClearSearch);
  }

  Future<void> _onLoadTraders(
    LoadTraders event,
    Emitter<TradersState> emit,
  ) async {
    emit(TradersLoading());
    final result = await getTradersUseCase(NoParams());
    result.fold(
      (failure) => emit(TradersError(failure.message)),
      (traders) => emit(TradersLoaded(traders)),
    );
  }

  Future<void> _onSearchTraders(
    SearchTraders event,
    Emitter<TradersState> emit,
  ) async {
    emit(TradersLoading());
    final result = await searchTradersUseCase(SearchTradersParams(query: event.query));
    result.fold(
      (failure) => emit(TradersError(failure.message)),
      (traders) => emit(TradersLoaded(traders, isSearchResult: true)),
    );
  }

  Future<void> _onClearSearch(
    ClearSearch event,
    Emitter<TradersState> emit,
  ) async {
    add(const LoadTraders());
  }
}
