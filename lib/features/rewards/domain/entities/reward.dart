class Reward {
  final String id;
  final String name;
  final String description;
  final int ecoPoints;
  final List<String> imageUrls; // Lista de imágenes
  final String? category; // ej: "Museum", "Restaurant"
  final double? rating; // opcional

  Reward({
    required this.id,
    required this.name,
    required this.description,
    required this.ecoPoints,
    required this.imageUrls,
    this.category,
    this.rating,
  });
}
