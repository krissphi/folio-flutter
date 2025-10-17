import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/viewmodels/post_viewmodel.dart';
import '../../core/routes/app_routes.dart';
import '../widgets/post_list_item.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/empty_state_widget.dart';

class PostsPage extends StatefulWidget {
  const PostsPage({super.key});

  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();
  String _selectedStatus = 'all';

  @override
  bool get wantKeepAlive => true;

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
      status: _selectedStatus == 'all' ? null : _selectedStatus,
      perPage: 15,
    );
  }

  void _loadMorePosts() {
    final viewModel = Provider.of<PostViewModel>(context, listen: false);
    viewModel.loadMorePosts();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Important for AutomaticKeepAliveClientMixin
    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _selectedStatus = value;
              });
              _loadPosts();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('All Posts')),
              const PopupMenuItem(value: 'published', child: Text('Published')),
              const PopupMenuItem(value: 'draft', child: Text('Draft')),
            ],
          ),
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
            return const EmptyStateWidget(
              icon: Icons.article_outlined,
              message: 'No posts found',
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
