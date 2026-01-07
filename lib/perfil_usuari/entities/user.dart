class User {
  final String uid;
  final String name;
  final String surname;
  final String username;
  final String? profilePicture;
  final double valorationsScore;

  User({
    required this.uid,
    required this.name,
    required this.surname,
    required this.username,
    this.profilePicture,
    required this.valorationsScore,
  });

  String get fullName => '$name $surname';
  String? get photoUrl => profilePicture;
  double get rating => valorationsScore;
}
