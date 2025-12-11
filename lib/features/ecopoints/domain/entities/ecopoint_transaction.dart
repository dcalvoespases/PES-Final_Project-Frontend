import 'package:equatable/equatable.dart';

class EcoPointTransaction extends Equatable {
  final String id;
  final int points;
  final String type; // 'earn' o 'spend'
  final String description;
  final DateTime date;

  const EcoPointTransaction({
    required this.id,
    required this.points,
    required this.type,
    required this.description,
    required this.date,
  });

  @override
  List<Object?> get props => [id, points, type, description, date];
}
