class Reward {
  final String id;
  final String? backendRewardId; // ID real de la recompensa en la tabla 'Reward'
  final String name;
  final String description;
  final String? content; // Texto largo específico del reward
  final int ecoPoints;
  final bool available;
  final List<String> imageUrls; // Lista de imágenes
  final String? category; // ej: "Museum", "Restaurant"
  final double? rating; // opcional
  final String? institutionName;
  final String? institutionId; // ID de la institución autora
  final String? state; // Estado de la publicación (Pending/Completed/Cancelled)
  final DateTime? publishedAt;

  Reward({
    required this.id,
    this.backendRewardId,
    required this.name,
    required this.description,
    required this.ecoPoints,
    required this.imageUrls,
    this.content,
    this.available = true,
    this.category,
    this.rating,
    this.institutionName,
    this.institutionId,
    this.state,
    this.publishedAt,
  });
}
