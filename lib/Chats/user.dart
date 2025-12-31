// chat_user.dart
class User {
  final String id;
  final String username;
  final String? name;
  final String? email;
  final String? avatarUrl;

  User({
    required this.id,
    required this.username,
    this.name,
    this.email,
    this.avatarUrl,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: (json['id'] ?? json['_id'] ?? json['uid'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      name: json['name']?.toString(),
      email: json['email']?.toString(),
      avatarUrl: json['profile_picture']?.toString() ?? json['avatarUrl']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
    };
  }
}
