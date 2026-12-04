import 'package:flutter_bloc/flutter_bloc.dart';
import '../../food/models/food_model.dart';
import '../data/admin_repository.dart';
import 'admin_foods_state.dart';

class AdminFoodsCubit extends Cubit<AdminFoodsState> {
  final AdminRepository _adminRepository;

  AdminFoodsCubit({AdminRepository? adminRepository})
      : _adminRepository = adminRepository ?? AdminRepository(),
        super(const AdminFoodsInitial());

  Future<void> loadFoodsAndCategories() async {
    emit(const AdminFoodsLoading());
    try {
      final foods = await _adminRepository.fetchAllFoods();
      final categories = await _adminRepository.fetchCategories();
      emit(AdminFoodsLoaded(foods: foods, categories: categories));
    } catch (e) {
      emit(AdminFoodsError(e.toString()));
    }
  }

  void searchFoods(String query) {
    if (state is AdminFoodsLoaded) {
      emit((state as AdminFoodsLoaded).copyWith(searchQuery: query));
    }
  }

  void selectCategory(String? categoryId) {
    if (state is AdminFoodsLoaded) {
      emit(
        (state as AdminFoodsLoaded).copyWith(
          selectedCategoryId: categoryId,
          clearCategory: categoryId == null,
        ),
      );
    }
  }

  Future<String?> toggleAvailability(FoodModel food) async {
    if (state is! AdminFoodsLoaded) return null;
    final current = state as AdminFoodsLoaded;
    emit(current.copyWith(isBusy: true));

    final err = await _adminRepository.updateFood(
      food.id,
      {'isAvailable': !food.isAvailable},
    );

    if (err == null) {
      final freshFoods = await _adminRepository.fetchAllFoods();
      emit(current.copyWith(foods: freshFoods, isBusy: false));
      return null;
    }
    emit(current.copyWith(isBusy: false));
    return err;
  }

  Future<String?> saveFood({
    String? foodId,
    required Map<String, dynamic> payload,
  }) async {
    if (state is! AdminFoodsLoaded) return null;
    final current = state as AdminFoodsLoaded;
    emit(current.copyWith(isBusy: true));

    final err = foodId == null
        ? await _adminRepository.createFood(payload)
        : await _adminRepository.updateFood(foodId, payload);

    if (err == null) {
      final freshFoods = await _adminRepository.fetchAllFoods();
      emit(current.copyWith(foods: freshFoods, isBusy: false));
      return null;
    }
    emit(current.copyWith(isBusy: false));
    return err;
  }

  Future<String?> deleteFood(String foodId) async {
    if (state is! AdminFoodsLoaded) return null;
    final current = state as AdminFoodsLoaded;
    emit(current.copyWith(isBusy: true));

    final err = await _adminRepository.deleteFood(foodId);
    if (err == null) {
      final freshFoods = await _adminRepository.fetchAllFoods();
      emit(current.copyWith(foods: freshFoods, isBusy: false));
      return null;
    }
    emit(current.copyWith(isBusy: false));
    return err;
  }
}
