import '../../domain/entities/user.dart';

class UserModel extends User {
  final String? backendId;

  const UserModel({
    required super.uid,
    required super.email,
    required super.name,
    required super.username,
    required super.role,
    required super.points,
    required super.streak,
    super.surname,
    super.language,
    this.backendId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Intentar extraer el backendId de múltiples fuentes (id local o claims anidadas)
    final backendId = (json['user_id'] ?? 
                       json['id'] ?? 
                       json['backendId'] ?? 
                       json['raw_id'])?.toString();
    
    return UserModel(
      uid: (json['uid'] ?? json['user_id'] ?? json['id'] ?? '').toString(),
      backendId: backendId,
      email: json['email'] as String? ?? '',
      name: json['name'] as String? ?? '',
      surname: json['surname'] as String?,
      username: json['username'] as String? ?? '',
      role: json['role'] as String? ?? 'user',
      points: json['points'] as int? ?? 0,
      streak: json['streak'] as int? ?? 0,
      language: json['language'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'backendId': backendId,
      'email': email,
      'name': name,
      'surname': surname,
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
