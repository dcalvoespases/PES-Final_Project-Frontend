class UserProduct {
  final String id;
  final String title;
  final String? imageUrl;
  final double price;
  final bool isActive;

  UserProduct({
    required this.id,
    required this.title,
    this.imageUrl,
    required this.price,
    required this.isActive,
  });
}
