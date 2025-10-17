import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../models/pagination.dart';
import '../services/api_service.dart';

class PostViewModel extends ChangeNotifier {
  List<Post> _posts = [];
  Pagination? _pagination;
  bool _isLoading = false;
  String? _errorMessage;
  Post? _selectedPost;

  List<Post> get posts => _posts;
  Pagination? get pagination => _pagination;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Post? get selectedPost => _selectedPost;

  Future<void> fetchPosts({
    String? status,
    int? categoryId,
    String? search,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    int perPage = 10,
    int page = 1,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await ApiService.getPosts(
        status: status,
        categoryId: categoryId,
        search: search,
        sortBy: sortBy,
        sortOrder: sortOrder,
        perPage: perPage,
        page: page,
      );

      _posts = result['posts'] as List<Post>;
      _pagination = result['pagination'] as Pagination;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPostById(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedPost = await ApiService.getPost(id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createPost(Post post) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newPost = await ApiService.createPost(post);
      _posts.insert(0, newPost);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePost(int id, Map<String, dynamic> updates) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedPost = await ApiService.updatePost(id, updates);
      final index = _posts.indexWhere((post) => post.id == id);
      if (index != -1) {
        _posts[index] = updatedPost;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePost(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await ApiService.deletePost(id);
      _posts.removeWhere((post) => post.id == id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadMorePosts({
    String? status,
    int? categoryId,
    String? search,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    if (_pagination != null && _pagination!.hasNextPage && !_isLoading) {
      final nextPage = _pagination!.currentPage + 1;
      try {
        final result = await ApiService.getPosts(
          status: status,
          categoryId: categoryId,
          search: search,
          sortBy: sortBy,
          sortOrder: sortOrder,
          page: nextPage,
          perPage: _pagination!.perPage,
        );

        _posts.addAll(result['posts'] as List<Post>);
        _pagination = result['pagination'] as Pagination;
        notifyListeners();
      } catch (e) {
        _errorMessage = e.toString();
        notifyListeners();
      }
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSelectedPost() {
    _selectedPost = null;
    notifyListeners();
  }

  void clearPosts() {
    _posts = [];
    _pagination = null;
    _errorMessage = null;
    notifyListeners();
  }
}
