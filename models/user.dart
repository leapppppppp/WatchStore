class User {
  final String id;
  final String name;
  final String email;
  final String token;
  final String role;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.token,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json, String token) {
    return User(
      id: json["_id"] ?? '',
      name: json["name"] ?? '',
      email: json["email"] ?? '',
      role: json["role"] ?? "user",
      token: token,
    );
  }
}
