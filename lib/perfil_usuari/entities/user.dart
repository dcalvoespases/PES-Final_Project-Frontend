class User {
  final String id;
  final String name;
  final String username;
  final String? photoUrl;
  final double rating; // puntuación media del usuario

  User({
    required this.id,
    required this.name,
    required this.username,
    this.photoUrl,
    required this.rating,
  });
}
