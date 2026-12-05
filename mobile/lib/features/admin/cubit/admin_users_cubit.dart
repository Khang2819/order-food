import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/admin_repository.dart';
import 'admin_users_state.dart';

class AdminUsersCubit extends Cubit<AdminUsersState> {
  final AdminRepository _adminRepository;

  AdminUsersCubit({AdminRepository? adminRepository})
      : _adminRepository = adminRepository ?? AdminRepository(),
        super(const AdminUsersInitial());

  Future<void> loadUsers() async {
    emit(const AdminUsersLoading());
    try {
      final users = await _adminRepository.fetchUsers();
      emit(AdminUsersLoaded(allUsers: users));
    } catch (e) {
      emit(AdminUsersError(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  void search(String query) {
    final current = state;
    if (current is AdminUsersLoaded) {
      emit(current.copyWith(searchQuery: query));
    }
  }

  void filterByRole(String role) {
    final current = state;
    if (current is AdminUsersLoaded) {
      emit(current.copyWith(roleFilter: role));
    }
  }
}
