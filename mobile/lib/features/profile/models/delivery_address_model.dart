class DeliveryAddressModel {
  final String id;
  final String title;
  final String address;
  final String note;
  final bool isDefault;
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
