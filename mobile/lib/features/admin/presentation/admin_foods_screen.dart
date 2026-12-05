import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../cubit/admin_foods_cubit.dart';
import '../cubit/admin_foods_state.dart';
import 'admin_categories_screen.dart';
import 'widgets/admin_food_form_sheet.dart';
import 'widgets/admin_food_manage_card.dart';

class AdminFoodsScreen extends StatelessWidget {
  const AdminFoodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminFoodsCubit()..loadFoodsAndCategories(),
      child: const _AdminFoodsView(),
    );
  }
}

class _AdminFoodsView extends StatelessWidget {
  const _AdminFoodsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Quản lý Thực đơn',
          style: TextStyle(
            color: AppColors.textMain,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Quản lý danh mục',
            icon: const Icon(Icons.category_outlined, color: AppColors.textMain),
            onPressed: () async {
              await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminCategoriesScreen(),
                ),
              );
              if (context.mounted) {
                context.read<AdminFoodsCubit>().loadFoodsAndCategories();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textMain),
            onPressed: () =>
                context.read<AdminFoodsCubit>().loadFoodsAndCategories(),
          ),
        ],
      ),
      floatingActionButton: BlocBuilder<AdminFoodsCubit, AdminFoodsState>(
        builder: (context, state) {
          final categories =
              state is AdminFoodsLoaded ? state.categories : const [];
          return FloatingActionButton.extended(
            heroTag: 'admin_foods_fab',
            backgroundColor: AppColors.primaryRust,
            onPressed: () => AdminFoodFormSheet.show(
              context,
              categories: List.from(categories),
            ),
            icon: const Icon(Icons.add_rounded, color: Colors.white),
            label: const Text(
              'Thêm món mới',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          );
        },
      ),
      body: BlocBuilder<AdminFoodsCubit, AdminFoodsState>(
        builder: (context, state) {
          if (state is AdminFoodsLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryRust),
            );
          }

          if (state is AdminFoodsError) {
            return Center(
              child: Text(
                state.message,
                style: const TextStyle(color: AppColors.textSub),
              ),
            );
          }

          if (state is AdminFoodsLoaded) {
            final foods = state.filteredFoods;

            return Column(
              children: [
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Column(
                    children: [
                      Container(
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: TextField(
                          onChanged: (q) =>
                              context.read<AdminFoodsCubit>().searchFoods(q),
                          decoration: const InputDecoration(
                            hintText: 'Tìm tên món ăn trong thực đơn...',
                            hintStyle: TextStyle(
                              fontSize: 13,
                              color: AppColors.textHint,
                            ),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: AppColors.textHint,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                      if (state.categories.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildCatChip(
                                label: 'Tất cả',
                                selected: state.selectedCategoryId == null,
                                onTap: () => context
                                    .read<AdminFoodsCubit>()
                                    .selectCategory(null),
                              ),
                              ...state.categories.map(
                                (cat) => _buildCatChip(
                                  label: '${cat.icon} ${cat.name}',
                                  selected: state.selectedCategoryId == cat.id,
                                  onTap: () => context
                                      .read<AdminFoodsCubit>()
                                      .selectCategory(cat.id),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.primaryRust,
                    onRefresh: () => context
                        .read<AdminFoodsCubit>()
                        .loadFoodsAndCategories(),
                    child: foods.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 80),
                              Center(
                                child: Text(
                                  'Không tìm thấy món ăn nào',
                                  style: TextStyle(color: AppColors.textSub),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
                            itemCount: foods.length,
                            itemBuilder: (context, index) {
                              final food = foods[index];
                              return AdminFoodManageCard(
                                food: food,
                                onToggleAvailability: (_) => context
                                    .read<AdminFoodsCubit>()
                                    .toggleAvailability(food),
                                onEdit: () => AdminFoodFormSheet.show(
                                  context,
                                  existingFood: food,
                                  categories: state.categories,
                                ),
                                onDelete: () async {
                                  final err = await context
                                      .read<AdminFoodsCubit>()
                                      .deleteFood(food.id);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(err ?? 'Đã xóa món ăn!'),
                                        backgroundColor: err == null
                                            ? AppColors.primaryRust
                                            : Colors.redAccent,
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                          ),
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildCatChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primaryRust,
        backgroundColor: const Color(0xFFF3F4F6),
        showCheckmark: false,
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : AppColors.textSub,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide.none,
        ),
      ),
    );
  }
}
