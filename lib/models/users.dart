
class Users {
  final int id;
  final String username;
  final String avatarUrl;

  const Users({
    required this.id,
    required this.username,
    required this.avatarUrl,
  });

  factory Users.fromJson(Map<String, dynamic> json) {
    return Users(
      id: json['id'] as int,
      username: json['username'] as String? ?? "",
      avatarUrl: json['avatarUrl'] as String? ?? "",
    );
  }
}
