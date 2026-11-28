import '../models/category_model.dart';
import '../models/food_model.dart';

abstract class AllFoodsState {}

class AllFoodsInitial extends AllFoodsState {}

class AllFoodsLoading extends AllFoodsState {}

class AllFoodsLoaded extends AllFoodsState {
  final List<CategoryModel> categories;
  final List<FoodModel> foods;
  final String selectedCategoryId;
  final String selectedSortBy;
  final String searchQuery;
  final bool isFiltering;

  AllFoodsLoaded({
    required this.categories,
    required this.foods,
    this.selectedCategoryId = 'all',
    this.selectedSortBy = 'popular',
    this.searchQuery = '',
    this.isFiltering = false,
  });

  AllFoodsLoaded copyWith({
    List<CategoryModel>? categories,
    List<FoodModel>? foods,
    String? selectedCategoryId,
    String? selectedSortBy,
    String? searchQuery,
    bool? isFiltering,
  }) {
    return AllFoodsLoaded(
      categories: categories ?? this.categories,
      foods: foods ?? this.foods,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      selectedSortBy: selectedSortBy ?? this.selectedSortBy,
      searchQuery: searchQuery ?? this.searchQuery,
      isFiltering: isFiltering ?? this.isFiltering,
    );
  }
}

class AllFoodsError extends AllFoodsState {
  final String message;
  AllFoodsError(this.message);
}
