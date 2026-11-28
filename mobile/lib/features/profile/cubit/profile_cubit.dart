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
      emit(state.copyWith(isUpdating: false));
      return false;
    } catch (_) {
      emit(state.copyWith(isUpdating: false));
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
}
