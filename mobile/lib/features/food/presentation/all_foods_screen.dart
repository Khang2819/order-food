import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../cubit/all_foods_cubit.dart';
import '../cubit/all_foods_state.dart';
import '../models/category_model.dart';
import 'food_detail_screen.dart';
import 'widgets/category_selector.dart';
import 'widgets/food_item_card.dart';
import 'widgets/home_search_bar.dart';

class AllFoodsScreen extends StatelessWidget {
  final String initialCategoryId;
  final String title;

  const AllFoodsScreen({
    super.key,
    this.initialCategoryId = 'all',
    this.title = 'Tất cả món ngon',
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AllFoodsCubit(initialCategoryId: initialCategoryId)..initData(),
      child: _AllFoodsScreenView(defaultTitle: title),
    );
  }
}

class _AllFoodsScreenView extends StatefulWidget {
  final String defaultTitle;

  const _AllFoodsScreenView({required this.defaultTitle});

  @override
  State<_AllFoodsScreenView> createState() => _AllFoodsScreenViewState();
}

class _AllFoodsScreenViewState extends State<_AllFoodsScreenView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _getTitle(AllFoodsState state) {
    if (state is AllFoodsLoaded) {
      if (state.selectedCategoryId == 'all') return widget.defaultTitle;
      final cat = state.categories.firstWhere(
        (c) => c.id == state.selectedCategoryId,
        orElse: () => CategoryModel(id: '', name: widget.defaultTitle, icon: ''),
      );
      return cat.name;
    }
    return widget.defaultTitle;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AllFoodsCubit, AllFoodsState>(
      builder: (context, state) {
        final selectedCategoryId =
            state is AllFoodsLoaded ? state.selectedCategoryId : 'all';
        final selectedSortBy =
            state is AllFoodsLoaded ? state.selectedSortBy : 'popular';
        final categories =
            state is AllFoodsLoaded ? state.categories : const <CategoryModel>[];

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0.5,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppColors.textMain,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              _getTitle(state),
              style: const TextStyle(
                color: AppColors.textMain,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      color: AppColors.textMain,
                      size: 24,
                    ),
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.primaryRust,
                          shape: BoxShape.circle,
                        ),
                        child: const Text(
                          '3',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                onPressed: () {},
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Column(
            children: [
              // 1. Ô tìm kiếm món ăn (Dùng chung HomeSearchBar sắc nét giống hệt trang Home)
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: HomeSearchBar(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (val) {
                    FocusScope.of(context).unfocus();
                    context.read<AllFoodsCubit>().fetchFoods(search: val);
                  },
                  onClearTap: () {
                    _searchController.clear();
                    setState(() {});
                    FocusScope.of(context).unfocus();
                    context.read<AllFoodsCubit>().fetchFoods(search: '');
                  },
                ),
              ),

              // 2. Thanh Danh mục (Categories) lướt ngang
              if (categories.isNotEmpty)
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: CategorySelector(
                    categories: categories,
                    selectedCategoryId: selectedCategoryId,
                    onCategorySelected: (id) {
                      context.read<AllFoodsCubit>().fetchFoods(categoryId: id);
                    },
                  ),
                ),

              // 3. Thanh bộ lọc sắp xếp (Sorting Chips)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Colors.grey.shade200, width: 0.8),
                    bottom: BorderSide(color: Colors.grey.shade200, width: 0.8),
                  ),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildSortChip(context, 'Phổ biến nhất', 'popular', selectedSortBy),
                      const SizedBox(width: 8),
                      _buildSortChip(context, 'Đánh giá cao ★', 'rating', selectedSortBy),
                      const SizedBox(width: 8),
                      _buildSortChip(context, 'Giá tăng dần ↑', 'price_asc', selectedSortBy),
                      const SizedBox(width: 8),
                      _buildSortChip(context, 'Giá giảm dần ↓', 'price_desc', selectedSortBy),
                    ],
                  ),
                ),
              ),

              // 4. Danh sách món ăn theo State
              Expanded(
                child: _buildBody(context, state),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, AllFoodsState state) {
    if (state is AllFoodsLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryRust),
      );
    }

    if (state is AllFoodsError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 48, color: AppColors.textSub),
              const SizedBox(height: 12),
              Text(
                state.message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSub),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.read<AllFoodsCubit>().initData(),
                child: const Text(
                  'Thử lại',
                  style: TextStyle(
                    color: AppColors.primaryRust,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (state is AllFoodsLoaded) {
      if (state.isFiltering) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primaryRust),
        );
      }

      if (state.foods.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off_rounded, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              const Text(
                'Không tìm thấy món ăn phù hợp',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMain,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Hãy thử tìm từ khóa hoặc danh mục khác nhé!',
                style: TextStyle(fontSize: 13, color: AppColors.textSub),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        color: AppColors.primaryRust,
        onRefresh: () =>
            context.read<AllFoodsCubit>().fetchFoods(forceRefresh: true),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: state.foods.length,
          itemBuilder: (context, index) {
            final food = state.foods[index];
            return FoodItemCard(
              food: food,
              onAddToCart: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Đã thêm "${food.name.replaceAll('\n', ' ')}" vào giỏ hàng!',
                    ),
                    duration: const Duration(seconds: 1),
                    backgroundColor: AppColors.primaryRust,
                  ),
                );
              },
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FoodDetailScreen(food: food),
                  ),
                );
              },
            );
          },
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildSortChip(
    BuildContext context,
    String label,
    String value,
    String selectedSortBy,
  ) {
    final isSelected = selectedSortBy == value;
    return GestureDetector(
      onTap: () => context.read<AllFoodsCubit>().fetchFoods(sortBy: value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryRust.withValues(alpha: 0.1)
              : AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primaryRust : Colors.grey.shade300,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppColors.primaryRust : AppColors.textMain,
          ),
        ),
      ),
    );
  }
}
