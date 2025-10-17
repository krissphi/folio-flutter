import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/viewmodels/post_viewmodel.dart';
import '../../data/models/category.dart' as models;
import '../../core/routes/app_routes.dart';
import '../widgets/post_list_item.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/empty_state_widget.dart';

class CategoryPostsPage extends StatefulWidget {
  final models.Category category;

  const CategoryPostsPage({super.key, required this.category});

  @override
  State<CategoryPostsPage> createState() => _CategoryPostsPageState();
}

class _CategoryPostsPageState extends State<CategoryPostsPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPosts();
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _loadMorePosts();
      }
    });
  }

  void _loadPosts() {
    final viewModel = Provider.of<PostViewModel>(context, listen: false);
    viewModel.fetchPosts(
      categoryId: widget.category.id,
      perPage: 15,
    );
  }

  void _loadMorePosts() {
    final viewModel = Provider.of<PostViewModel>(context, listen: false);
    viewModel.loadMorePosts(categoryId: widget.category.id);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPosts,
          ),
        ],
      ),
      body: Consumer<PostViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading && viewModel.posts.isEmpty) {
            return const LoadingWidget(message: 'Loading posts...');
          }

          if (viewModel.errorMessage != null && viewModel.posts.isEmpty) {
            return ErrorStateWidget(
              message: viewModel.errorMessage!,
              onRetry: _loadPosts,
            );
          }

          if (viewModel.posts.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.article_outlined,
              message: 'No posts in ${widget.category.name}',
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              _loadPosts();
            },
            child: ListView.builder(
              controller: _scrollController,
              itemCount: viewModel.posts.length + 1,
              itemBuilder: (context, index) {
                if (index == viewModel.posts.length) {
                  if (viewModel.pagination?.hasNextPage ?? false) {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  return const SizedBox.shrink();
                }

                final post = viewModel.posts[index];
                return PostListItem(
                  post: post,
                  onTap: () => AppRoutes.navigateToPostDetail(context, post),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
