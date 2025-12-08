import 'package:equatable/equatable.dart';

abstract class ValorationEvent extends Equatable {
  const ValorationEvent();
  @override
  List<Object?> get props => [];
}

class LoadValorationsForReservation extends ValorationEvent {
  final String reservationId;
  final String? currentUserId;
  const LoadValorationsForReservation(this.reservationId, {this.currentUserId});
  @override
  List<Object?> get props => [reservationId, currentUserId];
}

class SubmitValoration extends ValorationEvent {
  final String reservationId;
  final double score;
  final String comment;
  final String backendJwt;
  const SubmitValoration({required this.reservationId, required this.score, required this.comment, required this.backendJwt});
  @override
  List<Object?> get props => [reservationId, score, comment];
}
