import 'package:bloc/bloc.dart';

import '../../domain/entities/valoration.dart';
import '../../domain/repositories/valoration_repository.dart';
import 'valoration_event.dart';
import 'valoration_state.dart';

class ValorationBloc extends Bloc<ValorationEvent, ValorationState> {
  final ValorationRepository repository;
  ValorationBloc({required this.repository}) : super(ValorationInitial()) {
    on<LoadValorationsForReservation>(_onLoadValorations);
    on<SubmitValoration>(_onSubmitValoration);
  }

  Future<void> _onLoadValorations(LoadValorationsForReservation event, Emitter<ValorationState> emit) async {
    emit(ValorationLoading());
    try {
      final list = await repository.getByReservation(event.reservationId);
      final hasUserValued = event.currentUserId != null && list.any((v) => v.valorationOwner == event.currentUserId);
      emit(ValorationLoadSuccess(valorations: list, hasUserValued: hasUserValued));
    } catch (e) {
      emit(ValorationFailure(message: e.toString()));
    }
  }

  Future<void> _onSubmitValoration(SubmitValoration event, Emitter<ValorationState> emit) async {
    emit(ValorationSubmitting());
    try {
      final created = await repository.create(event.reservationId, event.score, event.comment, event.backendJwt);
      emit(ValorationSubmitSuccess(created));
    } catch (e) {
      emit(ValorationFailure(message: e.toString()));
    }
  }
}
