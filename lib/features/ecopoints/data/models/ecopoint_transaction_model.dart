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
    final amount = (json['amount'] ?? json['points'] ?? 0) as num;
    String type = amount < 0 ? 'spend' : 'earn';
    
    if (source != null) {
      final upperSource = source.toUpperCase();
      if (upperSource.contains('SALE') || 
          upperSource.contains('SPEND') || 
          upperSource.contains('REDEEM') ||
          upperSource.contains('BUY') ||
          upperSource.contains('PURCHASE') ||
          upperSource.contains('CANJE') ||
          upperSource.contains('BESCANVI') ||
          upperSource.contains('REWARD')) {
        type = 'spend';
      }
    }
    
    return EcoPointTransactionModel(
      id: json['history_id'] ?? json['id'] ?? '',
      points: amount.abs().toInt(),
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
