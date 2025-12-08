import '../../domain/entities/reward.dart';

class RewardModel extends Reward {
  RewardModel({
    required String id,
    required String name,
    required String description,
    required int ecoPoints,
    required List<String> imageUrls,
    String? category,
    double? rating,
  }) : super(
    id: id,
    name: name,
    description: description,
    ecoPoints: ecoPoints,
    imageUrls: imageUrls,
    category: category,
    rating: rating,
  );

  factory RewardModel.fromJson(Map<String, dynamic> json) {
    return RewardModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      ecoPoints: json['ecoPoints'] ?? 0,
      imageUrls: List<String>.from(json['imageUrls'] ?? []),
      category: json['category'],
      rating: (json['rating'] as num?)?.toDouble(),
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
