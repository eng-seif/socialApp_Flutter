class Stories {
  final int id;
  final int userId;
  final String username;
  final String userAvatarUrl;
  final String imageUrl;
  final String caption;
  final DateTime createdAt;
  final bool isViewed;

  const Stories({
    required this.id,
    required this.userId,
    required this.username,
    required this.userAvatarUrl,
    required this.imageUrl,
    required this.caption,
    required this.createdAt,
    required this.isViewed,
  });

  factory Stories.fromJson(Map<String, dynamic> json) {
    return Stories(
      id: (json['id'] as num).toInt(),
      userId: (json['userId'] as num).toInt(),
      username: json['username'] as String,
      userAvatarUrl: json['userAvatarUrl'] as String,
      imageUrl: json['imageUrl'] as String,
      caption: json['caption'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isViewed: json['isViewed'] as bool? ?? false,
    );
  }
}
