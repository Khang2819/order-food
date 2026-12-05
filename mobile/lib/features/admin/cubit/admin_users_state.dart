import '../models/admin_user_model.dart';

abstract class AdminUsersState {
  const AdminUsersState();
}

class AdminUsersInitial extends AdminUsersState {
  const AdminUsersInitial();
}

class AdminUsersLoading extends AdminUsersState {
  const AdminUsersLoading();
}

class AdminUsersLoaded extends AdminUsersState {
  final List<AdminUserModel> allUsers;
  final String searchQuery;
  final String roleFilter; // 'all', 'user', 'admin'

  const AdminUsersLoaded({
    required this.allUsers,
    this.searchQuery = '',
    this.roleFilter = 'all',
  });

  List<AdminUserModel> get filteredUsers {
    final query = searchQuery.trim().toLowerCase();
    return allUsers.where((u) {
      final matchesRole =
          roleFilter == 'all' || u.role.toLowerCase() == roleFilter;
      if (!matchesRole) return false;
      if (query.isEmpty) return true;
      return u.name.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query) ||
          u.phone.toLowerCase().contains(query);
    }).toList();
  }

  int get customerCount =>
      allUsers.where((u) => u.role.toLowerCase() == 'user').length;

  int get adminCount =>
      allUsers.where((u) => u.role.toLowerCase() == 'admin').length;

  AdminUsersLoaded copyWith({
    List<AdminUserModel>? allUsers,
    String? searchQuery,
    String? roleFilter,
  }) {
    return AdminUsersLoaded(
      allUsers: allUsers ?? this.allUsers,
      searchQuery: searchQuery ?? this.searchQuery,
      roleFilter: roleFilter ?? this.roleFilter,
    );
  }
}

class AdminUsersError extends AdminUsersState {
  final String message;

  const AdminUsersError(this.message);
}
