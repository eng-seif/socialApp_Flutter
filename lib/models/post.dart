import 'package:flutter/material.dart';

class Post {
  final int id;
  final int userId;
  final String authorName;
  final String authorUsername;
  final String authorAvatarUrl;
  final bool authorVerified;
  final String caption;
  final String? imageUrl;
  final String? location;
  final String category;
  final List<String> tags;
  final DateTime createdAt;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;
  final bool isBookmarked;

  const Post({
    required this.id,
    required this.userId,
    required this.authorName,
    required this.authorUsername,
    required this.authorAvatarUrl,
    required this.authorVerified,
    required this.caption,
    this.imageUrl,
    this.location,
    required this.category,
    required this.tags,
    required this.createdAt,
    required this.likesCount,
    required this.commentsCount,
    required this.isLiked,
    required this.isBookmarked,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: (json['id'] as num).toInt(),
      userId: (json['userId'] as num).toInt(),
      authorName: json['authorName'] as String? ?? '',
      authorUsername: json['authorUsername'] as String? ?? '',
      authorAvatarUrl: json['authorAvatarUrl'] as String? ?? '',
      authorVerified: json['authorVerified'] as bool? ?? false,
      caption: json['caption'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      location: json['location'] as String?,
      category: json['category'] as String? ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: DateTime.parse(json['createdAt'] as String),
      likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
      commentsCount: (json['commentsCount'] as num?)?.toInt() ?? 0,
      isLiked: json['isLiked'] as bool? ?? false,
      isBookmarked: json['isBookmarked'] as bool? ?? false,
    );
  }
}