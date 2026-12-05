import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/admin_repository.dart';
import 'admin_categories_state.dart';

class AdminCategoriesCubit extends Cubit<AdminCategoriesState> {
  final AdminRepository _adminRepository;

  AdminCategoriesCubit({AdminRepository? adminRepository})
      : _adminRepository = adminRepository ?? AdminRepository(),
        super(const AdminCategoriesInitial());

  Future<void> loadCategories() async {
    emit(const AdminCategoriesLoading());
    try {
      final list = await _adminRepository.fetchCategories();
      emit(AdminCategoriesLoaded(categories: list));
    } catch (e) {
      emit(AdminCategoriesError(e.toString()));
    }
  }

  Future<String?> saveCategory({
    String? categoryId,
    required Map<String, dynamic> payload,
  }) async {
    if (state is! AdminCategoriesLoaded) return null;
    final current = state as AdminCategoriesLoaded;
    emit(current.copyWith(isBusy: true));

    final err =
        categoryId == null
            ? await _adminRepository.createCategory(payload)
            : await _adminRepository.updateCategory(categoryId, payload);

    if (err == null) {
      final fresh = await _adminRepository.fetchCategories();
      emit(AdminCategoriesLoaded(categories: fresh, isBusy: false));
      return null;
    }
    emit(current.copyWith(isBusy: false));
    return err;
  }

  Future<String?> deleteCategory(String categoryId) async {
    if (state is! AdminCategoriesLoaded) return null;
    final current = state as AdminCategoriesLoaded;
    emit(current.copyWith(isBusy: true));

    final err = await _adminRepository.deleteCategory(categoryId);
    if (err == null) {
      final fresh = await _adminRepository.fetchCategories();
      emit(AdminCategoriesLoaded(categories: fresh, isBusy: false));
      return null;
    }
    emit(current.copyWith(isBusy: false));
    return err;
  }
}
