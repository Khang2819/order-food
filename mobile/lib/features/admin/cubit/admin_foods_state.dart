import '../../food/models/category_model.dart';
import '../../food/models/food_model.dart';

abstract class AdminFoodsState {
  const AdminFoodsState();
}

class AdminFoodsInitial extends AdminFoodsState {
  const AdminFoodsInitial();
}

class AdminFoodsLoading extends AdminFoodsState {
  const AdminFoodsLoading();
}

class AdminFoodsLoaded extends AdminFoodsState {
  final List<FoodModel> foods;
  final List<CategoryModel> categories;
  final String searchQuery;
  final String? selectedCategoryId;
  final bool isBusy;

  const AdminFoodsLoaded({
    required this.foods,
    required this.categories,
    this.searchQuery = '',
    this.selectedCategoryId,
    this.isBusy = false,
  });

  List<FoodModel> get filteredFoods {
    return foods.where((food) {
      final matchesCat = selectedCategoryId == null ||
          selectedCategoryId!.isEmpty ||
          food.categoryId == selectedCategoryId;
      final q = searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty || food.name.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();
  }

  AdminFoodsLoaded copyWith({
    List<FoodModel>? foods,
    List<CategoryModel>? categories,
    String? searchQuery,
    String? selectedCategoryId,
    bool clearCategory = false,
    bool? isBusy,
  }) {
    return AdminFoodsLoaded(
      foods: foods ?? this.foods,
      categories: categories ?? this.categories,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategoryId: clearCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      isBusy: isBusy ?? this.isBusy,
    );
  }
}

class AdminFoodsError extends AdminFoodsState {
  final String message;
  const AdminFoodsError(this.message);
}
