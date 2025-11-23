import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.uid,
    required super.email,
    required super.name,
    super.surname,
    super.profilePicture,
    required super.username,
    required super.role,
    required super.points,
    required super.streak,
    super.language,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      surname: json['surname'] as String?,
      profilePicture: json['profilePicture'] as String?,
      username: json['username'] as String,
      role: json['role'] as String? ?? 'user',
      points: json['points'] as int? ?? 0,
      streak: json['streak'] as int? ?? 0,
      language: json['language'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'surname': surname,
      'profilePicture': profilePicture,
      'username': username,
      'role': role,
      'points': points,
      'streak': streak,
      'language': language,
    };
  }

  factory UserModel.fromFirebase(
    String uid,
    String email,
    String displayName,
  ) {
    return UserModel(
      uid: uid,
      email: email,
      name: displayName,
      username: email.split('@')[0],
      role: 'user',
      points: 0,
      streak: 0,
    );
  }
}
