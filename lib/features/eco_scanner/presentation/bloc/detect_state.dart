part of 'detect_bloc.dart';

abstract class DetectState extends Equatable {
  const DetectState();

  @override
  List<Object?> get props => [];
}

class DetectInitial extends DetectState {}

class DetectLoading extends DetectState {}

class DetectSuccess extends DetectState {
  final WasteDetectionResponse result;

  const DetectSuccess(this.result);

  @override
  List<Object?> get props => [result];
}

class DetectFailure extends DetectState {
  final String message;

  const DetectFailure(this.message);

  @override
  List<Object?> get props => [message];
}
