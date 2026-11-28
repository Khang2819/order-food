import '../models/delivery_address_model.dart';

class ProfileState {
  final String name;
  final String phone;
  final String email;
  final String avatar;
  final List<DeliveryAddressModel> addresses;
  final bool isLoading;
  final bool isUpdating;

  const ProfileState({
    this.name = 'Nguyễn Văn Khang',
    this.phone = '0901 234 567',
    this.email = 'khang.nguyen@vietnam.vn',
    this.avatar = '',
    this.addresses = const [],
    this.isLoading = false,
    this.isUpdating = false,
  });

  ProfileState copyWith({
    String? name,
    String? phone,
    String? email,
    String? avatar,
    List<DeliveryAddressModel>? addresses,
    bool? isLoading,
    bool? isUpdating,
  }) {
    return ProfileState(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
      addresses: addresses ?? this.addresses,
      isLoading: isLoading ?? this.isLoading,
      isUpdating: isUpdating ?? this.isUpdating,
    );
  }
}
