import '../../domain/entities/profile.dart';

class ProfileModel extends Profile {
  const ProfileModel({
    required super.id,
    required super.name,
    super.surname,
    required super.username,
    required super.email,
    required super.points,
    super.phone,
    super.address,
    super.birthDate,
    super.description,
    super.language,
  });

  /// Desde JSON (API response)
  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['user_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      surname: json['surname'],
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      points: json['points'] ?? 0,
      phone: json['phone']?.toString(),
      address: json['address'],
      birthDate: json['birth_date'] != null
          ? DateTime.tryParse(json['birth_date'])
          : null,
      description: json['description'],
      language: json['language'],
    );
  }

  /// Hacia JSON (para guardar en caché)
  Map<String, dynamic> toJson() {
    return {
      'user_id': id,
      'name': name,
      'surname': surname,
      'username': username,
      'email': email,
      'points': points,
      'phone': phone,
      'address': address,
      'birth_date': birthDate?.toIso8601String(),
      'description': description,
      'language': language,
    };
  }
}
