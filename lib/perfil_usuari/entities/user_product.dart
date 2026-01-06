class UserProduct {
  final String id;
  final String title;
  final String? imageUrl;
  final double price;
  final bool isActive;
  final String? description;
  final String? state;
  final bool? confirmed;
  final String? reservationId;
  final String? reservationDate;

  UserProduct({
    required this.id,
    required this.title,
    this.imageUrl,
    required this.price,
    required this.isActive,
    this.description,
    this.state,
    this.confirmed,
    this.reservationId,
    this.reservationDate,
  });
}
