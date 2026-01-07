import '../../domain/entities/reward.dart';

class RewardModel extends Reward {
  RewardModel({
    required super.id,
    super.backendRewardId,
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
    // 🔍 BUSQUEDA AGRESIVA DE DATOS (Relaciones de Prisma/Node)
    // Buscamos el objeto de recompensa en cualquier lugar posible
    final Map<String, dynamic>? rewardData = 
        (json['reward'] ?? json['Reward'] ?? json['recompensa'] ?? 
         json['item'] ?? json['publication'] ?? json['Publication']) as Map<String, dynamic>?;
    
    // Si no hay objeto anidado, el 'pubData' podría ser el propio JSON de la raíz
    final Map<String, dynamic>? pubData = 
        (json['publication'] ?? json['Publication'] ?? 
         (json.containsKey('publication_id') ? json : null)) as Map<String, dynamic>?;

    // 📷 IMAGEN (Exploración profunda)
    final media = json['publication_media'] ?? pubData?['publication_media'] ?? 
                  rewardData?['publication_media'] ?? json['Media'];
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

    // 💰 PRECIO Y PUNTOS (Búsqueda multi-clave)
    final pointsPrice =
        json['points_price'] ??
        rewardData?['points_price'] ??
        json['pointsPrice'] ??
        pubData?['points_price'] ??
        json['price'] ??
        rewardData?['price'] ??
        0;

    // 🆔 IDENTIFICACIÓN DE IDs (Lógica Ultra-Agresiva)
    // 1. Intentamos extraer IDs de publicación
    final String pubId = (json['publication_id'] ?? 
                         pubData?['publication_id'] ??
                         rewardData?['publication_id'] ?? 
                         json['pub_id'] ?? 
                         json['publicationId'] ??
                         '').toString();

    // 2. Intentamos extraer IDs de recompensa
    final String rewardId = (json['reward_id'] ?? 
                             rewardData?['reward_id'] ?? 
                             rewardData?['id'] ??
                             json['reward_uuid'] ??
                             json['id_reward'] ?? 
                             json['rewardId'] ??
                             pubData?['reward_id'] ??
                             json['reward_publication_id'] ?? 
                             '').toString();

    // 3. Resolución final de la identidad del objeto
    String id = 'unknown';
    if (pubId.isNotEmpty && pubId != 'null' && pubId.length > 10) {
      id = pubId;
    } else if (rewardId.isNotEmpty && rewardId != 'null' && rewardId.length > 10) {
      id = rewardId;
    } else {
      // Si seguimos sin ID, buscamos CUALQUIER UUID en el objeto
      final allValues = json.values.whereType<String>().toList();
      for (var val in allValues) {
        if (val.length > 30 && val.contains('-')) { // Formato UUID
          id = val;
          break;
        }
      }
      // Fallback a 'id' de la raíz si es largo
      if (id == 'unknown' && json['id'] != null && json['id'].toString().length > 10) {
        id = json['id'].toString();
      }
    }

    // 📝 TÍTULO / NOMBRE (Búsqueda agresiva)
    final name = (json['title'] ?? 
                  pubData?['title'] ?? 
                  rewardData?['title'] ??
                  json['name'] ?? 
                  rewardData?['name'] ??
                  json['name_reward'] ??
                  json['reward_name'] ??
                  'Recompensa').toString();

    // 📖 DESCRIPCIÓN
    final rawDescription = json['description']?.toString() ?? 
                           pubData?['description']?.toString() ?? 
                           rewardData?['description']?.toString() ??
                           '';
    final content = rewardData?['content']?.toString() ?? json['content']?.toString();
    final safeDescription = rawDescription.isNotEmpty ? rawDescription : (content ?? '');

    // 🏛️ INSTITUCIÓN
    String? institutionName;
    String? institutionId;
    final instData = json['institution'] ?? pubData?['institution'] ?? rewardData?['institution'];
    if (instData is Map) {
      institutionName = instData['name']?.toString() ?? 
                        instData['registered_user']?['name']?.toString();
      institutionId = (instData['institution_id'] ?? instData['id'])?.toString();
    }

    // Diagnóstico en consola
    if (id != 'unknown' && id != 'null') {
      print('💎 DEBUG RewardModel Ultra-Parsed -> ID: $id, Name: $name (Price: $pointsPrice)');
    }

    // Estado y disponibilidad
    final rawState = json['publication_state']?.toString() ?? 
                     pubData?['publication_state']?.toString() ?? 
                     rewardData?['publication_state']?.toString();
    
    final isPending = rawState == null || rawState.toLowerCase() == 'pending';
    final isAvailable = (rewardData?['available'] as bool? ?? 
                        json['available'] as bool? ?? 
                        true) && isPending;

    return RewardModel(
      id: id,
      backendRewardId: rewardId.isNotEmpty && rewardId != 'null' ? rewardId : null,
      name: name,
      description: safeDescription,
      content: content,
      ecoPoints: pointsPrice is num ? pointsPrice.toInt() : int.tryParse(pointsPrice.toString()) ?? 0,
      imageUrls: mediaUrls.isNotEmpty ? mediaUrls : [],
      available: isAvailable,
      category: json['category']?.toString(),
      rating: (json['rating'] as num?)?.toDouble(),
      institutionName: institutionName,
      institutionId: institutionId,
      state: rawState,
      publishedAt: DateTime.tryParse((json['date'] ?? json['created_at'] ?? '').toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reward_id': backendRewardId,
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
      backendRewardId: backendRewardId,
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
