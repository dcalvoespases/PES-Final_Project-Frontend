// chat_user.dart
class User {
  final String id;
  final String username;
  final String? name;
  final String? email;

  User({
    required this.id,
    required this.username,
    this.name,
    this.email,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: (json['id'] ?? json['_id'] ?? json['uid'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      name: json['name']?.toString(),
      email: json['email']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
    };
  }
}
