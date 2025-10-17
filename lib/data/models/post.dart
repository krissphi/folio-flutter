import 'user.dart';
import 'category.dart';

class Post {
  final int id;
  final int userId;
  final int categoryId;
  final String title;
  final String slug;
  final String content;
  final String? coverImage;
  final String status;
  final DateTime? publishedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final User user;
  final Category category;

  Post({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.title,
    required this.slug,
    required this.content,
    this.coverImage,
    required this.status,
    this.publishedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
    required this.category,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      userId: json['user_id'],
      categoryId: json['category_id'],
      title: json['title'],
      slug: json['slug'],
      content: json['content'],
      coverImage: json['cover_image'],
      status: json['status'],
      publishedAt: json['published_at'] != null
          ? DateTime.parse(json['published_at'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      user: User.fromJson(json['user']),
      category: Category.fromJson(json['category']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'category_id': categoryId,
      'title': title,
      'slug': slug,
      'content': content,
      'cover_image': coverImage,
      'status': status,
      'published_at': publishedAt?.toIso8601String(),
    };
  }
}

