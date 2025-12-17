/// =============================================================================
/// DATA LAYER: Model
/// =============================================================================
/// Modelo para serialización JSON ↔ Dart de usuarios traders
/// =============================================================================
library;

import '../../domain/entities/trader_user.dart';

class TraderUserModel extends TraderUser {
  const TraderUserModel({
    required super.id,
    required super.name,
    required super.town,
    required super.avatarUrl,
    super.description,
    super.ecoPoints,
    super.productsCount,
  });

  /// Desde JSON (cuando tengas API backend)
  factory TraderUserModel.fromJson(Map<String, dynamic> json) {
    return TraderUserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      town: json['town'] as String,
      avatarUrl: json['avatar_url'] as String,
      description: json['description'] as String?,
      ecoPoints: json['eco_points'] as int?,
      productsCount: json['products_count'] as int?,
    );
  }

  /// A JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'town': town,
      'avatar_url': avatarUrl,
      'description': description,
      'eco_points': ecoPoints,
      'products_count': productsCount,
    };
  }

  /// Constructor para datos locales hardcoded
  factory TraderUserModel.fromLocal(Map<String, dynamic> localData, int index) {
    return TraderUserModel(
      id: localData['id'] ?? 'u$index',
      name: localData['name'] ?? '',
      town: localData['town'] ?? '',
      avatarUrl: localData['avatar'] ?? '',
      ecoPoints: localData['ecoPoints'] as int? ?? 0,
      productsCount: localData['productsCount'] as int? ?? 0,
    );
  }
}
