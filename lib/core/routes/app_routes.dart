import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../ui/pages/home_page.dart';
import '../../ui/pages/posts_page.dart';
import '../../ui/pages/post_detail_page.dart';
import '../../ui/pages/categories_page.dart';
import '../../ui/pages/category_posts_page.dart';
import '../../data/viewmodels/post_viewmodel.dart';
import '../../data/models/post.dart';
import '../../data/models/category.dart' as models;

class AppRoutes {
  // Route names
  static const String home = '/';
  static const String posts = '/posts';
  static const String postDetail = '/posts/detail';
  static const String categories = '/categories';
  static const String categoryPosts = '/categories/posts';

  // Route generator
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const HomePage());

      case posts:
        return MaterialPageRoute(builder: (_) => const PostsPage());

      case postDetail:
        final post = settings.arguments as Post;
        return MaterialPageRoute(builder: (_) => PostDetailPage(post: post));

      case categories:
        return MaterialPageRoute(builder: (_) => const CategoriesPage());

      case categoryPosts:
        final category = settings.arguments as models.Category;
        return MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => PostViewModel(),
            child: CategoryPostsPage(category: category),
          ),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }

  // Helper methods untuk navigation
  static void navigateToHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(context, home, (route) => false);
  }

  static void navigateToPosts(BuildContext context) {
    Navigator.pushNamed(context, posts);
  }

  static void navigateToPostDetail(BuildContext context, Post post) {
    Navigator.pushNamed(context, postDetail, arguments: post);
  }

  static void navigateToCategories(BuildContext context) {
    Navigator.pushNamed(context, categories);
  }

  static void navigateToCategoryPosts(
      BuildContext context, models.Category category) {
    Navigator.pushNamed(context, categoryPosts, arguments: category);
  }

  // Back navigation
  static void goBack(BuildContext context) {
    Navigator.pop(context);
  }
}
