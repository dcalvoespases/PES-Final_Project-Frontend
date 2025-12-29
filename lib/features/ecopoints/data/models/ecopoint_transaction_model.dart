import '../../domain/entities/ecopoint_transaction.dart';

class EcoPointTransactionModel extends EcoPointTransaction {
  const EcoPointTransactionModel({
    required super.id,
    required super.points,
    required super.type,
    required super.description,
    required super.date,
  });

  factory EcoPointTransactionModel.fromJson(Map<String, dynamic> json) {
    // Mapeo de source a type
    final source = json['source'] as String?;
    String type = 'earn'; // Por defecto
    
    if (source != null) {
      if (source.contains('SALE') || source.contains('SPEND') || source.contains('REDEEM')) {
        type = 'spend';
      }
    }
    
    return EcoPointTransactionModel(
      id: json['history_id'] ?? json['id'] ?? '',
      points: (json['amount'] ?? json['points'] ?? 0).abs(),
      type: type,
      description: json['description'] ?? '',
      date: json['created_at'] != null 
          ? DateTime.parse(json['created_at'])
          : (json['date'] != null ? DateTime.parse(json['date']) : DateTime.now()),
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
