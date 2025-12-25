import '../../domain/entities/valoration.dart';

class ValorationModel extends Valoration {
  ValorationModel({
    required super.id,
    required super.score,
    required super.comment,
    required super.reservationId,
    required super.valorationOwner,
    required super.valorationTarget,
    super.createdAt,
  });

  factory ValorationModel.fromJson(Map<String, dynamic> json) {
    return ValorationModel(
      id: json['id']?.toString() ?? '',
      score: (json['score'] is num) ? (json['score'] as num).toDouble() : double.tryParse('${json['score']}') ?? 0.0,
      comment: json['comment'] ?? '',
      reservationId: json['reservation_id']?.toString() ?? '',
      valorationOwner: json['valoration_owner']?.toString() ?? '',
      valorationTarget: json['valoration_target']?.toString() ?? '',
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'score': score,
        'comment': comment,
        'reservation_id': reservationId,
        'valoration_owner': valorationOwner,
        'valoration_target': valorationTarget,
        'created_at': createdAt?.toIso8601String(),
      };
}
