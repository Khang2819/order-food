import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/profile_repository.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepository _profileRepository;

  ProfileCubit({ProfileRepository? profileRepository})
      : _profileRepository = profileRepository ?? ProfileRepository(),
        super(const ProfileState());

  Future<void> loadProfile() async {
    emit(state.copyWith(isLoading: true));
    try {
      final result = await _profileRepository.fetchMe();
      emit(
        state.copyWith(
          name: result.name,
          phone: result.phone,
          email: result.email,
          avatar: result.avatar,
          addresses: result.addresses,
          favoriteIds: result.favoriteIds,
          isLoading: false,
        ),
      );
    } catch (_) {
      emit(state.copyWith(isLoading: false));
    }
  }

  Future<bool> updateProfile({
    String? name,
    String? phone,
    String? avatarPath,
  }) async {
    emit(state.copyWith(isUpdating: true));
    try {
      final result = await _profileRepository.updateProfile(
        name: name,
        phone: phone,
        avatarPath: avatarPath,
      );
      if (result != null) {
        emit(
          state.copyWith(
            name: result.name,
            phone: result.phone,
            email: result.email,
            avatar: result.avatar,
            addresses: result.addresses,
            isUpdating: false,
          ),
        );
        return true;
      }
      emit(state.copyWith(isUpdating: false, errorMessage: 'Không nhận được dữ liệu phản hồi'));
      return false;
    } on DioException catch (e) {
      final serverMsg = e.response?.data is Map
          ? (e.response?.data['message']?.toString())
          : null;
      final msg = serverMsg ?? 'Lỗi mạng (${e.response?.statusCode ?? e.type.name})';
      debugPrint('❌ updateProfile DioException: $msg | ${e.response?.data}');
      emit(state.copyWith(isUpdating: false, errorMessage: msg));
      return false;
    } catch (e) {
      debugPrint('❌ updateProfile Error: $e');
      emit(state.copyWith(isUpdating: false, errorMessage: e.toString()));
      return false;
    }
  }

  Future<bool> addAddress({
    required String title,
    required String address,
    String note = '',
    bool isDefault = false,
  }) async {
    emit(state.copyWith(isUpdating: true));
    try {
      final updatedList = await _profileRepository.addAddress(
        title: title,
        address: address,
        note: note,
        isDefault: isDefault,
      );
      emit(state.copyWith(addresses: updatedList, isUpdating: false));
      return true;
    } catch (_) {
      emit(state.copyWith(isUpdating: false));
      return false;
    }
  }

  Future<bool> deleteAddress(String addressId) async {
    emit(state.copyWith(isUpdating: true));
    try {
      final updatedList = await _profileRepository.deleteAddress(addressId);
      emit(state.copyWith(addresses: updatedList, isUpdating: false));
      return true;
    } catch (_) {
      emit(state.copyWith(isUpdating: false));
      return false;
    }
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    emit(state.copyWith(isUpdating: true));
    final errorMsg = await _profileRepository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    emit(state.copyWith(isUpdating: false));
    return errorMsg;
  }

  Future<void> loadFavorites() async {
    emit(state.copyWith(isLoadingFavorites: true));
    final foods = await _profileRepository.getFavorites();
    emit(
      state.copyWith(
        favoriteFoods: foods,
        favoriteIds: foods.map((e) => e.id).toList(),
        isLoadingFavorites: false,
      ),
    );
  }

  Future<bool?> toggleFavorite(String foodId) async {
    final isFavorite = await _profileRepository.toggleFavorite(foodId);
    if (isFavorite == null) return null;

    final updatedIds = List<String>.from(state.favoriteIds);
    var updatedFoods = state.favoriteFoods;
    if (isFavorite) {
      if (!updatedIds.contains(foodId)) updatedIds.add(foodId);
    } else {
      updatedIds.remove(foodId);
      updatedFoods = updatedFoods.where((f) => f.id != foodId).toList();
    }
    emit(state.copyWith(favoriteIds: updatedIds, favoriteFoods: updatedFoods));
    return isFavorite;
  }
}
