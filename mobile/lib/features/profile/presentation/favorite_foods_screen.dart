import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../food/presentation/food_detail_screen.dart';
import '../../food/presentation/widgets/food_item_card.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';

class FavoriteFoodsScreen extends StatefulWidget {
  const FavoriteFoodsScreen({super.key});

  @override
  State<FavoriteFoodsScreen> createState() => _FavoriteFoodsScreenState();
}

class _FavoriteFoodsScreenState extends State<FavoriteFoodsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileCubit>().loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textMain),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Món ăn yêu thích',
          style: TextStyle(
            color: AppColors.textMain,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          if (state.isLoadingFavorites && state.favoriteFoods.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryRust),
            );
          }

          if (state.favoriteFoods.isEmpty) {
            return RefreshIndicator(
              color: AppColors.primaryRust,
              onRefresh: () => context.read<ProfileCubit>().loadFavorites(),
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Icon(
                    Icons.favorite_border_rounded,
                    size: 64,
                    color: Color(0xFFD1D5DB),
                  ),
                  SizedBox(height: 14),
                  Center(
                    child: Text(
                      'Bạn chưa có món ăn yêu thích nào',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMain,
                      ),
                    ),
                  ),
                  SizedBox(height: 6),
                  Center(
                    child: Text(
                      'Hãy bấm ở món ăn bạn thích để lưu lại đây nhé!',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSub,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: AppColors.primaryRust,
            onRefresh: () => context.read<ProfileCubit>().loadFavorites(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.favoriteFoods.length,
              itemBuilder: (context, index) {
                final food = state.favoriteFoods[index];
                return FoodItemCard(
                  food: food,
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
        },
      ),
    );
  }
}
