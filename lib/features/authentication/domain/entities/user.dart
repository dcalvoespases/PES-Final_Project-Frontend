import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String uid;
  final String email;
  final String name;
  final String? surname;
  final String username;
  final String role;
  final int points;
  final int streak;
  final String? language;

  const User({
    required this.uid,
    required this.email,
    required this.name,
    required this.username, required this.role, required this.points, required this.streak, this.surname,
    this.language,
  });

  @override
  List<Object?> get props => [
        uid,
        email,
        name,
        surname,
        username,
        role,
        points,
        streak,
        language,
      ];
}
