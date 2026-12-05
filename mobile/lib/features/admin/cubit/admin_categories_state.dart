import '../../food/models/category_model.dart';

abstract class AdminCategoriesState {
  const AdminCategoriesState();
}

class AdminCategoriesInitial extends AdminCategoriesState {
  const AdminCategoriesInitial();
}

class AdminCategoriesLoading extends AdminCategoriesState {
  const AdminCategoriesLoading();
}

class AdminCategoriesLoaded extends AdminCategoriesState {
  final List<CategoryModel> categories;
  final bool isBusy;

  const AdminCategoriesLoaded({
    required this.categories,
    this.isBusy = false,
  });

  AdminCategoriesLoaded copyWith({
    List<CategoryModel>? categories,
    bool? isBusy,
  }) {
    return AdminCategoriesLoaded(
      categories: categories ?? this.categories,
      isBusy: isBusy ?? this.isBusy,
    );
  }
}

class AdminCategoriesError extends AdminCategoriesState {
  final String message;
  const AdminCategoriesError(this.message);
}
