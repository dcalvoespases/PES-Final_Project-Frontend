class RewardPreview {
  final String id;
  final String title;
  final String? imageUrl;
  final double price;
  final bool isAvailable;

  RewardPreview({
    required this.id,
    required this.title,
    this.imageUrl,
    required this.price,
    required this.isAvailable,
  });
}
