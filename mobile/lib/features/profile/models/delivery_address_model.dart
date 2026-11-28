class DeliveryAddressModel {
  final String id;
  final String title; // "Nhà riêng", "Công ty"
  final String address; // "123 Nguyễn Huệ, Phường Bến Nghé, Quận 1, TP.HCM"
  final String note; // "Lầu 4, bấm chuông", "Gặp lễ tân tòa nhà A"
  final bool isDefault; // true nếu là địa chỉ mặc định

  const DeliveryAddressModel({
    required this.id,
    required this.title,
    required this.address,
    this.note = '',
    this.isDefault = false,
  });

  factory DeliveryAddressModel.fromJson(Map<String, dynamic> json) {
    return DeliveryAddressModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? json['tag'] ?? 'Nhà riêng',
      address: json['address'] ?? '',
      note: json['note'] ?? '',
      isDefault: json['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'address': address,
      'note': note,
      'isDefault': isDefault,
    };
  }
}
