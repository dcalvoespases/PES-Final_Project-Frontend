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
    required super.username,
    required super.town,
    super.avatarUrl,
    super.description,
    super.ecoPoints,
    super.productsCount,
  });

  /// Desde JSON (cuando tengas API backend)
  factory TraderUserModel.fromJson(Map<String, dynamic> json) {
    return TraderUserModel(
      id: (json['uid'] ?? json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? json['displayName'] ?? 'Usuario').toString(),
      username: (json['username'] ?? json['user_name'] ?? '').toString(),
      town: (json['town'] ?? json['city'] ?? '').toString(),
      avatarUrl:
          json['profile_picture']?.toString() ??
          json['avatar_url']?.toString() ??
          json['avatarUrl']?.toString() ??
          json['picture']?.toString() ??
          json['photoURL']?.toString(),
      description: json['description']?.toString(),
      ecoPoints: int.tryParse(json['eco_points']?.toString() ?? ''),
      productsCount: int.tryParse(json['products_count']?.toString() ?? ''),
    );
  }

  /// A JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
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
      username: localData['username'] ?? 'user$index',
      town: localData['town'] ?? '',
      avatarUrl: localData['avatarUrl']?.toString(),
      ecoPoints: localData['ecoPoints'] as int? ?? 0,
      productsCount: localData['productsCount'] as int? ?? 0,
    );
  }
}
