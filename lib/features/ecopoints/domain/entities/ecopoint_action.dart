import 'package:equatable/equatable.dart';

class EcoPointAction extends Equatable {
  final String? id;
  final String type; // 'deixalleria', 'brossa', 'event'
  final String description;
  final String? location;
  final DateTime date;
  final String? imageUrl;
  final bool validated;
  final int? pointsAwarded;

  const EcoPointAction({
    this.id,
    required this.type,
    required this.description,
    this.location,
    required this.date,
    this.imageUrl,
    this.validated = false,
    this.pointsAwarded,
  });

  @override
  List<Object?> get props => [
        id,
        type,
        description,
        location,
        date,
        imageUrl,
        validated,
        pointsAwarded,
      ];
}
