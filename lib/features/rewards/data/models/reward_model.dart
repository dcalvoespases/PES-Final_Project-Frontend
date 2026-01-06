import '../../domain/entities/reward.dart';

class RewardModel extends Reward {
  RewardModel({
    required super.id,
    required super.name,
    required super.description,
    required super.ecoPoints,
    required super.imageUrls,
    super.content,
    super.available,
    super.category,
    super.rating,
    super.institutionName,
    super.institutionId,
    super.state,
    super.publishedAt,
  });

  factory RewardModel.fromJson(Map<String, dynamic> json) {
    final rewardData = json['reward'] as Map<String, dynamic>?;

    // Imagen principal: publication_media puede ser lista u objeto
    final media = json['publication_media'];
    final List<String> mediaUrls = [];
    if (media is List) {
      for (final item in media) {
        if (item is Map && item['media_url'] != null) {
          mediaUrls.add(item['media_url'].toString());
        }
      }
    } else if (media is Map && media['media_url'] != null) {
      mediaUrls.add(media['media_url'].toString());
    }

    final rawDescription = json['description']?.toString() ?? '';
    final content = rewardData?['content']?.toString();
    final safeDescription = rawDescription.isNotEmpty
        ? rawDescription
        : (content ?? '');

    final pointsPrice =
        rewardData?['points_price'] ??
        json['pointsPrice'] ??
        json['price'] ??
        0;

    String? institutionName;
    String? institutionId;
    if (json['institution'] is Map) {
      final institution = json['institution'] as Map;
      institutionName =
          (institution['registered_user']?['name']) ??
          (institution['name'])?.toString();
      institutionId =
          (institution['institution_id'] ??
                  institution['id'] ??
                  json['institution_id'])
              ?.toString();
    }

    DateTime? publishedAt;
    if (json['date'] != null) {
      publishedAt = DateTime.tryParse(json['date'].toString());
    }

    // Fecha de compra
    final dateStr = json['purchase_date'] ?? json['created_at'] ?? json['date'];
    final purchaseDate = dateStr != null ? DateTime.tryParse(dateStr.toString()) : null;

    return RewardModel(
      id: (json['publication_id'] ?? json['id'] ?? '').toString(),
      name: (json['title'] ?? json['name'] ?? '').toString(),
      description: safeDescription,
      content: content,
      ecoPoints: pointsPrice is num
          ? pointsPrice.toInt()
          : int.tryParse(pointsPrice.toString()) ?? 0,
      imageUrls: mediaUrls.isNotEmpty
          ? mediaUrls
          : List<String>.from(json['imageUrls'] ?? []),
      available: rewardData?['available'] as bool? ?? true,
      category: json['category']?.toString(),
      rating: (json['rating'] as num?)?.toDouble(),
      institutionName: institutionName,
      institutionId: institutionId,
      state: json['publication_state']?.toString(),
      publishedAt: publishedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': name,
      'description': description,
      'content': content,
      'ecoPoints': ecoPoints,
      'available': available,
      'imageUrls': imageUrls,
      'category': category,
      'rating': rating,
      'institutionName': institutionName,
      'state': state,
      'publishedAt': publishedAt?.toIso8601String(),
    };
  }

  Reward toEntity() {
    return Reward(
      id: id,
      name: name,
      description: description,
      content: content,
      ecoPoints: ecoPoints,
      imageUrls: imageUrls,
      available: available,
      category: category,
      rating: rating,
      institutionName: institutionName,
      institutionId: institutionId,
      state: state,
      publishedAt: publishedAt,
    );
  }
}
