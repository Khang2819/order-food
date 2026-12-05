class AdminUserAddress {
  final String title;
  final String address;
  final bool isDefault;

  const AdminUserAddress({
    required this.title,
    required this.address,
    this.isDefault = false,
  });

  factory AdminUserAddress.fromJson(Map<String, dynamic> json) {
    return AdminUserAddress(
      title: (json['title'] ?? 'Địa chỉ').toString(),
      address: (json['address'] ?? '').toString(),
      isDefault: json['isDefault'] == true,
    );
  }
}

class AdminUserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String avatar;
  final String role;
  final List<AdminUserAddress> addresses;
  final int favoriteCount;
  final DateTime createdAt;

  const AdminUserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.avatar = '',
    this.role = 'user',
    this.addresses = const [],
    this.favoriteCount = 0,
    required this.createdAt,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';

  String get defaultAddressText {
    if (addresses.isEmpty) return '';
    final preferred = addresses.firstWhere(
      (a) => a.isDefault,
      orElse: () => addresses.first,
    );
    return preferred.address;
  }

  factory AdminUserModel.fromJson(Map<String, dynamic> json) {
    final rawAddresses = json['addresses'];
    final parsedAddresses =
        rawAddresses is List
            ? rawAddresses
                .whereType<Map>()
                .map((e) => AdminUserAddress.fromJson(Map<String, dynamic>.from(e)))
                .toList()
            : <AdminUserAddress>[];

    final rawFavorites = json['favorites'];
    final favCount = rawFavorites is List ? rawFavorites.length : 0;

    return AdminUserModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Người dùng').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      avatar: (json['avatar'] ?? '').toString(),
      role: (json['role'] ?? 'user').toString(),
      addresses: parsedAddresses,
      favoriteCount: favCount,
      createdAt:
          json['createdAt'] != null
              ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
              : DateTime.now(),
    );
  }
}
