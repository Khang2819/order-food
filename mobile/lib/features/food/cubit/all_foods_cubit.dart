import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/food_repository.dart';
import '../models/category_model.dart';
import 'all_foods_state.dart';

class AllFoodsCubit extends Cubit<AllFoodsState> {
  final FoodRepository _repository;

  List<CategoryModel> _cachedCategories = const [
    CategoryModel(id: 'all', name: 'Tất cả', icon: '🍽'),
  ];
  String _currentCategoryId = 'all';
  String _currentSortBy = 'popular';
  String _currentSearch = '';

  AllFoodsCubit({FoodRepository? repository, String initialCategoryId = 'all'})
      : _repository = repository ?? FoodRepository(),
        _currentCategoryId = initialCategoryId,
        super(AllFoodsInitial());

  Future<void> initData() async {
    emit(AllFoodsLoading());
    try {
      final fetchedCategories = await _repository.getCategories();
      _cachedCategories = [
        const CategoryModel(id: 'all', name: 'Tất cả', icon: '🍽'),
        ...fetchedCategories,
      ];
      await _loadFoods();
    } catch (e) {
      emit(AllFoodsError('Không thể tải danh sách món ăn: $e'));
    }
  }

  Future<void> fetchFoods({
    String? categoryId,
    String? sortBy,
    String? search,
    bool forceRefresh = false,
  }) async {
    // Kiểm tra xem bộ lọc hoặc từ khóa có thực sự thay đổi không
    final newCategoryId = categoryId ?? _currentCategoryId;
    final newSortBy = sortBy ?? _currentSortBy;
    final newSearch = search != null ? search.trim() : _currentSearch;

    // Nếu người dùng bấm dấu tích bàn phím mà chưa nhập chữ nào (hoặc bấm lại đúng tab đang chọn) -> Không load lại
    if (!forceRefresh &&
        state is AllFoodsLoaded &&
        newCategoryId == _currentCategoryId &&
        newSortBy == _currentSortBy &&
        newSearch == _currentSearch) {
      return;
    }

    _currentCategoryId = newCategoryId;
    _currentSortBy = newSortBy;
    _currentSearch = newSearch;

    await _loadFoods();
  }

  Future<void> _loadFoods() async {
    final currentFoods =
        state is AllFoodsLoaded ? (state as AllFoodsLoaded).foods : const [];

    emit(AllFoodsLoaded(
      categories: _cachedCategories,
      foods: currentFoods.cast(),
      selectedCategoryId: _currentCategoryId,
      selectedSortBy: _currentSortBy,
      searchQuery: _currentSearch,
      isFiltering: true,
    ));

    try {
      final foods = await _repository.getFoods(
        category: _currentCategoryId,
        search: _currentSearch,
        sortBy: _currentSortBy == 'popular' ? null : _currentSortBy,
      );

      emit(AllFoodsLoaded(
        categories: _cachedCategories,
        foods: foods,
        selectedCategoryId: _currentCategoryId,
        selectedSortBy: _currentSortBy,
        searchQuery: _currentSearch,
        isFiltering: false,
      ));
    } catch (e) {
      emit(AllFoodsError('Không thể tải món ăn: $e'));
    }
  }
}
