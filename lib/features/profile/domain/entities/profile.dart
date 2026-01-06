import 'package:equatable/equatable.dart';

class Profile extends Equatable {
  final String id;
  final String name;
  final String? surname;
  final String username;
  final String email;
  final int points;
  final String? phone;
  final String? address;
  final DateTime? birthDate;
  final String? description;
  final String? language;
  final String? role;
  final String? profilePicture;

  const Profile({
    required this.id,
    required this.name,
    required this.username, required this.email, required this.points, this.surname,
    this.phone,
    this.address,
    this.birthDate,
    this.description,
    this.language,
    this.role,
    this.profilePicture,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        surname,
        username,
        email,
        points,
        phone,
        address,
        birthDate,
        description,
        language,
        role,
        profilePicture,
      ];

  Profile copyWith({
    String? id,
    String? name,
    String? surname,
    String? username,
    String? email,
    int? points,
    String? phone,
    String? address,
    DateTime? birthDate,
    String? description,
    String? language,
    String? role,
    String? profilePicture,
  }) {
    return Profile(
      id: id ?? this.id,
      name: name ?? this.name,
      surname: surname ?? this.surname,
      username: username ?? this.username,
      email: email ?? this.email,
      points: points ?? this.points,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      birthDate: birthDate ?? this.birthDate,
      description: description ?? this.description,
      language: language ?? this.language,
      role: role ?? this.role,
      profilePicture: profilePicture ?? this.profilePicture,
    );
  }
}
