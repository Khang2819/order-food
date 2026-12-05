import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../../food/models/food_model.dart';
import '../models/delivery_address_model.dart';

class ProfileDataResult {
  final String name;
  final String phone;
  final String email;
  final String avatar;
  final List<DeliveryAddressModel> addresses;
  final List<String> favoriteIds;

  const ProfileDataResult({
    required this.name,
    required this.phone,
    required this.email,
    this.avatar = '',
    this.addresses = const [],
    this.favoriteIds = const [],
  });
}

class ProfileRepository {
  final ApiClient _apiClient;

  ProfileRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  static const List<DeliveryAddressModel> _fallbackAddresses = [
    DeliveryAddressModel(
      id: 'addr_1',
      title: 'Nhà riêng',
      address: '123 Nguyễn Huệ, Phường Bến Nghé, Quận 1, TP.HCM',
      note: 'Lầu 4, bấm chuông',
      isDefault: true,
    ),
    DeliveryAddressModel(
      id: 'addr_2',
      title: 'Công ty',
      address: 'Tòa nhà Bitexco Financial Tower, 2 Hải Triều, Q.1, TP.HCM',
      note: 'Gặp lễ tân tòa nhà A',
      isDefault: false,
    ),
  ];

  Future<ProfileDataResult> fetchMe() async {
    try {
      final response = await _apiClient.dio.get('/auth/me');
      if (response.statusCode == 200 && response.data['data'] != null) {
        final data = response.data['data'] as Map<String, dynamic>;
        final rawAddresses = (data['addresses'] as List?) ?? [];
        final parsedAddresses =
            rawAddresses
                .map(
                  (e) =>
                      DeliveryAddressModel.fromJson(e as Map<String, dynamic>),
                )
                .toList();

        final rawFavorites = (data['favorites'] as List?) ?? [];
        final parsedFavorites = rawFavorites
            .map((e) => e is Map ? (e['_id'] ?? e['id'] ?? '').toString() : e.toString())
            .where((id) => id.isNotEmpty)
            .toList();

        return ProfileDataResult(
          name: data['name'] ?? 'Người dùng Bếp Việt',
          phone: data['phone'] ?? '',
          email: data['email'] ?? '',
          avatar: data['avatar'] ?? '',
          addresses: parsedAddresses,
          favoriteIds: parsedFavorites,
        );
      }
    } catch (_) {
      // Fallback nếu chưa có mạng hoặc server Render đang khởi động
    }

    final savedName = await TokenStorage.getUserName();
    return ProfileDataResult(
      name:
          (savedName != null && savedName.isNotEmpty)
              ? savedName
              : 'Nguyễn Văn Khang',
      phone: '0901 234 567',
      email: 'khang.nguyen@vietnam.vn',
      avatar: '',
      addresses: _fallbackAddresses,
    );
  }

  // Cập nhật tên, SĐT hoặc upload ảnh đại diện (PUT /api/auth/profile)
  Future<ProfileDataResult?> updateProfile({
    String? name,
    String? phone,
    String? avatarPath,
  }) async {
    final Map<String, dynamic> formMap = {};
    if (name != null) formMap['name'] = name;
    if (phone != null) formMap['phone'] = phone;
    if (avatarPath != null && avatarPath.isNotEmpty) {
      final fileName = avatarPath.split(RegExp(r'[/\\]')).last;
      formMap['avatar'] = await MultipartFile.fromFile(
        avatarPath,
        filename: fileName,
      );
    }

    final formData = FormData.fromMap(formMap);
    final response = await _apiClient.dio.put('/auth/profile', data: formData);

    if (response.statusCode == 200 && response.data['data'] != null) {
      final data = response.data['data'] as Map<String, dynamic>;
      final rawAddresses = (data['addresses'] as List?) ?? [];
      return ProfileDataResult(
        name: data['name'] ?? '',
        phone: data['phone'] ?? '',
        email: data['email'] ?? '',
        avatar: data['avatar'] ?? '',
        addresses:
            rawAddresses
                .map(
                  (e) =>
                      DeliveryAddressModel.fromJson(e as Map<String, dynamic>),
                )
                .toList(),
      );
    }
    return null;
  }

  // Thêm địa chỉ mới (POST /api/auth/addresses)
  Future<List<DeliveryAddressModel>> addAddress({
    required String title,
    required String address,
    String note = '',
    bool isDefault = false,
  }) async {
    final response = await _apiClient.dio.post(
      '/auth/addresses',
      data: {
        'title': title,
        'address': address,
        'note': note,
        'isDefault': isDefault,
      },
    );
    final raw = (response.data['data'] as List?) ?? [];
    return raw
        .map((e) => DeliveryAddressModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Xóa địa chỉ (DELETE /api/auth/addresses/:addressId)
  Future<List<DeliveryAddressModel>> deleteAddress(String addressId) async {
    final response = await _apiClient.dio.delete('/auth/addresses/$addressId');
    final raw = (response.data['data'] as List?) ?? [];
    return raw
        .map((e) => DeliveryAddressModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Đổi mật khẩu (PUT /api/auth/change-password)
  // Trả về null nếu thành công, hoặc chuỗi thông báo lỗi nếu thất bại
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _apiClient.dio.put(
        '/auth/change-password',
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      );
      if (response.statusCode == 200) {
        return null;
      }
      return response.data['message'] ?? 'Không thể đổi mật khẩu';
    } on DioException catch (e) {
      return e.response?.data?['message'] ?? 'Mật khẩu hiện tại không đúng';
    } catch (_) {
      return 'Lỗi kết nối, vui lòng thử lại';
    }
  }

  Future<bool?> toggleFavorite(String foodId) async {
    try {
      final response = await _apiClient.dio.post('/auth/favorites/$foodId');
      if (response.statusCode == 200) {
        return response.data['isFavorite'] as bool?;
      }
      return null;
    } on DioException catch (_) {
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<List<FoodModel>> getFavorites() async {
    try {
      final response = await _apiClient.dio.get('/auth/favorites');
      if (response.statusCode == 200 && response.data['data'] is List) {
        return (response.data['data'] as List)
            .map((e) => FoodModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
