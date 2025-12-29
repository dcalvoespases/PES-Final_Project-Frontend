import 'package:equatable/equatable.dart';

import '../../domain/entities/valoration.dart';

abstract class ValorationState extends Equatable {
  const ValorationState();
  @override
  List<Object?> get props => [];
}

class ValorationInitial extends ValorationState {}

class ValorationLoading extends ValorationState {}

class ValorationLoadSuccess extends ValorationState {
  final List<Valoration> valorations;
  final bool hasUserValued;
  const ValorationLoadSuccess({required this.valorations, required this.hasUserValued});
  @override
  List<Object?> get props => [valorations, hasUserValued];
}

class ValorationSubmitting extends ValorationState {}

class ValorationSubmitSuccess extends ValorationState {
  final Valoration valoration;
  const ValorationSubmitSuccess(this.valoration);
  @override
  List<Object?> get props => [valoration];
}

class ValorationFailure extends ValorationState {
  final String message;
  final String? code;
  const ValorationFailure({required this.message, this.code});
  @override
  List<Object?> get props => [message, code];
}
