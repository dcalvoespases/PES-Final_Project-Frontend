import '../../domain/entities/ecopoint_transaction.dart';

class EcoPointTransactionModel extends EcoPointTransaction {
  const EcoPointTransactionModel({
    required String id,
    required int points,
    required String type,
    required String description,
    required DateTime date,
  }) : super(
          id: id,
          points: points,
          type: type,
          description: description,
          date: date,
        );

  factory EcoPointTransactionModel.fromJson(Map<String, dynamic> json) {
    return EcoPointTransactionModel(
      id: json['id'],
      points: json['points'],
      type: json['type'],
      description: json['description'],
      date: DateTime.parse(json['date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'points': points,
      'type': type,
      'description': description,
      'date': date.toIso8601String(),
    };
  }
}
