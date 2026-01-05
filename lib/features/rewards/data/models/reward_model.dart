import '../../domain/entities/reward.dart';

class RewardModel extends Reward {
  RewardModel({
    required super.id,
    required super.name,
    required super.description,
    required super.ecoPoints,
    required super.imageUrls,
    super.category,
    super.rating,
  });

  factory RewardModel.fromJson(Map<String, dynamic> json) {
    // IDs posibles
    final id = (json['id'] ?? json['_id'] ?? json['publication_id'] ?? '').toString();

    // Nombre/título
    final name = (json['name'] ?? json['title'] ?? json['rewardName'] ?? '').toString();

    // Descripción
    final description = (json['description'] ?? json['detail'] ?? json['body'] ?? '').toString();

    // Puntos/price
    int ecoPoints = 0;
    final pointsSources = [
      json['ecoPoints'],
      json['points'],
      json['price'],
      json['points_price'],
      json['cost'],
      json['rewardPoints'],
    ];
    for (final src in pointsSources) {
      if (src == null) continue;
      if (src is int) {
        ecoPoints = src;
        break;
      }
      final parsed = int.tryParse(src.toString());
      if (parsed != null) {
        ecoPoints = parsed;
        break;
      }
    }

    // Imágenes: imageUrls o publication_media[*].media_url
    List<String> imageUrls = [];
    if (json['imageUrls'] is List) {
      imageUrls = List<String>.from(json['imageUrls'].map((e) => e.toString()));
    } else if (json['publication_media'] is List) {
      imageUrls = (json['publication_media'] as List)
          .map((e) => (e is Map && e['media_url'] != null) ? e['media_url'].toString() : null)
          .whereType<String>()
          .toList();
    } else if (json['media_url'] != null) {
      imageUrls = [json['media_url'].toString()];
    }

    // Categoría y rating
    final category = json['category'] ?? json['type'];
    final ratingNum = json['rating'] ?? json['avg_rating'] ?? json['averageRating'];
    final rating = (ratingNum is num) ? ratingNum.toDouble() : double.tryParse(ratingNum?.toString() ?? '');

    return RewardModel(
      id: id,
      name: name,
      description: description,
      ecoPoints: ecoPoints,
      imageUrls: imageUrls,
      category: category?.toString(),
      rating: rating,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'ecoPoints': ecoPoints,
      'imageUrls': imageUrls,
      'category': category,
      'rating': rating,
    };
  }
}
