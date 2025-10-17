import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config/api_config.dart';
import '../models/category.dart' as models;
import '../models/post.dart';
import '../models/pagination.dart';

class ApiService {
  // ========== CATEGORIES ==========

  static Future<List<models.Category>> getCategories() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/categories'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['data'] as List)
            .map((category) => models.Category.fromJson(category))
            .toList();
      } else {
        throw Exception('Failed to load categories');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<models.Category> getCategory(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/categories/$id'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return models.Category.fromJson(data['data']);
      } else {
        throw Exception('Category not found');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<models.Category> createCategory(models.Category category) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/categories'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(category.toJson()),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return models.Category.fromJson(data['data']);
      } else {
        throw Exception('Failed to create category');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<models.Category> updateCategory(int id, models.Category category) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/categories/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(category.toJson()),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return models.Category.fromJson(data['data']);
      } else {
        throw Exception('Failed to update category');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<void> deleteCategory(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/categories/$id'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete category');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // ========== POSTS ==========

  static Future<Map<String, dynamic>> getPosts({
    String? status,
    int? categoryId,
    String? search,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    int perPage = 10,
    int page = 1,
  }) async {
    try {
      final queryParams = <String, String>{
        'sort_by': sortBy,
        'sort_order': sortOrder,
        'per_page': perPage.toString(),
        'page': page.toString(),
      };

      if (status != null) queryParams['status'] = status;
      if (categoryId != null) {
        queryParams['category_id'] = categoryId.toString();
      }
      if (search != null) queryParams['search'] = search;

      final uri = Uri.parse('${ApiConfig.baseUrl}/posts')
          .replace(queryParameters: queryParams);

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'posts': (data['data'] as List)
              .map((post) => Post.fromJson(post))
              .toList(),
          'pagination': Pagination.fromJson(data['pagination']),
        };
      } else {
        throw Exception('Failed to load posts');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Post> getPost(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/posts/$id'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Post.fromJson(data['data']);
      } else {
        throw Exception('Post not found');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Post> createPost(Post post) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/posts'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(post.toJson()),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return Post.fromJson(data['data']);
      } else {
        throw Exception('Failed to create post');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Post> updatePost(int id, Map<String, dynamic> updates) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/posts/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(updates),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Post.fromJson(data['data']);
      } else {
        throw Exception('Failed to update post');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<void> deletePost(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/posts/$id'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete post');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // ========== HEALTH CHECK ==========

  static Future<bool> checkHealth() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.healthUrl),
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
