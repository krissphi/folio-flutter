import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/viewmodels/category_viewmodel.dart';
import '../../core/routes/app_routes.dart';
import '../widgets/category_grid_item.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/empty_state_widget.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage>
    with AutomaticKeepAliveClientMixin {
  
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // Only load if categories are empty
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = Provider.of<CategoryViewModel>(context, listen: false);
      if (viewModel.categories.isEmpty && !viewModel.isLoading) {
        _loadCategories();
      }
    });
  }

  void _loadCategories() {
    final viewModel = Provider.of<CategoryViewModel>(context, listen: false);
    viewModel.fetchCategories();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Important for AutomaticKeepAliveClientMixin
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCategories,
          ),
        ],
      ),
      body: Consumer<CategoryViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const LoadingWidget(message: 'Loading categories...');
          }

          if (viewModel.errorMessage != null) {
            return ErrorStateWidget(
              message: viewModel.errorMessage!,
              onRetry: _loadCategories,
            );
          }

          if (viewModel.categories.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.category_outlined,
              message: 'No categories found',
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              _loadCategories();
            },
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: viewModel.categories.length,
              itemBuilder: (context, index) {
                final category = viewModel.categories[index];
                return CategoryGridItem(
                  category: category,
                  onTap: () => AppRoutes.navigateToCategoryPosts(context, category),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
