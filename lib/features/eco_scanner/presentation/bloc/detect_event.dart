part of 'detect_bloc.dart';

abstract class DetectEvent extends Equatable {
  const DetectEvent();

  @override
  List<Object?> get props => [];
}

class DetectRequested extends DetectEvent {
  final Uint8List imageBytes;
  final String? filename;

  const DetectRequested(this.imageBytes, {this.filename});

  @override
  List<Object?> get props => [imageBytes, filename];
}
