import 'package:equatable/equatable.dart';

abstract class EcoPointsEvent extends Equatable {
  const EcoPointsEvent();

  @override
  List<Object> get props => [];
}

class LoadCurrentPoints extends EcoPointsEvent {}

class LoadTransactionHistory extends EcoPointsEvent {}

class SubmitAction extends EcoPointsEvent {
  final String type;
  final String description;
  final String? location;
  final DateTime date;
  final String? imageUrl;

  const SubmitAction({
    required this.type,
    required this.description,
    this.location,
    required this.date,
    this.imageUrl,
  });

  @override
  List<Object> get props => [
        type,
        description,
        if (location != null) location!,
        date,
        if (imageUrl != null) imageUrl!,
      ];
}
