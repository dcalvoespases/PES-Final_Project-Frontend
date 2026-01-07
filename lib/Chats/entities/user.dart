// user.dart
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
      id: (json['uid'] ?? json['id'] ?? json['_id'] ?? json['userId'] ?? '').toString(),
      username: (json['username'] ?? json['user_name'] ?? '').toString(),
      name: (json['name'] ?? json['displayName'] ?? json['full_name'])?.toString(),
      email: json['email']?.toString(),
      avatarUrl: (json['profile_picture'] ?? json['avatar'] ?? json['avatarUrl'] ?? json['imageUrl'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        if (name != null) 'name': name,
        if (email != null) 'email': email,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
      };
}
