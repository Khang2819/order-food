import '../../../core/utils/date_formatter.dart';

class OrderItemModel {
  final String foodId;
  final String name;
  final String image;
  final double price;
  final int quantity;
  final String sizeName;
  final double sizePrice;
  final List<String> toppings;

  const OrderItemModel({
    required this.foodId,
    required this.name,
    this.image = '',
    required this.price,
    this.quantity = 1,
    this.sizeName = '',
    this.sizePrice = 0,
    this.toppings = const [],
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      foodId: json['food'] is Map
          ? (json['food']['_id'] ?? json['food']['id'] ?? '')
          : (json['food']?.toString() ?? ''),
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 1,
      sizeName: json['size'] is Map ? (json['size']['name'] ?? '') : '',
      sizePrice: json['size'] is Map ? (json['size']['price'] ?? 0).toDouble() : 0,
      toppings: json['toppings'] is List
          ? (json['toppings'] as List)
              .map((t) => t is Map ? (t['name']?.toString() ?? '') : t.toString())
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'food': foodId,
      'name': name,
      'image': image,
      'price': price,
      'quantity': quantity,
      'size': {'name': sizeName, 'price': sizePrice},
      'toppings': toppings.map((t) => {'name': t, 'price': 0}).toList(),
    };
  }
}

class OrderModel {
  final String id;
  final String customerName;
  final String customerPhone;
  final String restaurantName;
  final String restaurantLocation;
  final bool isRestaurantVerified;
  final String restaurantImage;
  final List<OrderItemModel> items;
  final String deliveryAddress;
  final String status; // 'pending', 'preparing', 'delivering', 'completed', 'cancelled'
  final String cancelReason;
  final double subtotal;
  final double shippingFee;
  final double serviceFee;
  final double discountAmount;
  final double totalAmount;
  final String paymentMethod; // 'momo', 'cash', 'zalopay', 'banking'
  final String paymentStatus; // 'pending', 'paid'
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    this.customerName = 'Khách hàng Bếp Việt',
    this.customerPhone = '0901 234 567',
    this.restaurantName = 'Quán Cơm Tấm Sài Gòn',
    this.restaurantLocation = 'Quận 1',
    this.isRestaurantVerified = true,
    this.restaurantImage = '',
    required this.items,
    this.deliveryAddress = '',
    this.status = 'completed',
    this.cancelReason = '',
    required this.subtotal,
    this.shippingFee = 16000,
    this.serviceFee = 3000,
    this.discountAmount = 0,
    required this.totalAmount,
    this.paymentMethod = 'momo',
    this.paymentStatus = 'pending',
    required this.createdAt,
  });

  bool get isPaid => paymentStatus.toLowerCase() == 'paid';

  String get formattedDate => DateFormatter.formatOrderDateTime(createdAt);

  String get statusLabel {
    switch (status.toLowerCase()) {
      case 'delivering':
        return 'Đang giao';
      case 'preparing':
        return 'Đang chuẩn bị';
      case 'completed':
        return 'Đã giao';
      case 'cancelled':
        return 'Đã hủy đơn';
      case 'pending':
      default:
        return 'Chờ nhận';
    }
  }

  String get paymentMethodLabel {
    switch (paymentMethod.toLowerCase()) {
      case 'momo':
        return 'Ví MoMo';
      case 'cash':
        return 'Tiền mặt (COD)';
      case 'zalopay':
        return 'Ví ZaloPay';
      case 'banking':
        return 'VietQR / Thẻ';
      default:
        return paymentMethod;
    }
  }

  // Tóm tắt danh sách món ngắn gọn hiển thị trên card (Ví dụ: "1× Cơm Tấm Sườn..., 1× Trà Lài...")
  String get itemsSummary {
    if (items.isEmpty) return 'Không có món';
    return items.map((item) => '${item.quantity}× ${item.name}').join(', ');
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    List<OrderItemModel> parsedItems = [];
    if (json['items'] is List) {
      parsedItems = (json['items'] as List)
          .map((item) => OrderItemModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    String firstItemImage = '';
    if (parsedItems.isNotEmpty && parsedItems.first.image.isNotEmpty) {
      firstItemImage = parsedItems.first.image;
    }

    String parsedCustomerName = 'Khách hàng Bếp Việt';
    String parsedCustomerPhone = '';
    if (json['user'] is Map) {
      parsedCustomerName = (json['user']['name'] ?? parsedCustomerName).toString();
      parsedCustomerPhone = (json['user']['phone'] ?? '').toString();
    }

    return OrderModel(
      id: json['_id'] ?? json['id'] ?? '',
      customerName: parsedCustomerName,
      customerPhone: parsedCustomerPhone,
      restaurantName: json['restaurantName'] ?? (parsedItems.isNotEmpty ? parsedItems.first.name : 'Bếp Việt'),
      restaurantLocation: json['restaurantLocation'] ?? 'Quận 1',
      isRestaurantVerified: json['isRestaurantVerified'] ?? true,
      restaurantImage: json['restaurantImage'] ?? firstItemImage,
      items: parsedItems,
      deliveryAddress: json['deliveryAddress'] is Map
          ? (json['deliveryAddress']['address'] ?? '')
          : (json['deliveryAddress']?.toString() ?? ''),
      status: json['status'] ?? 'pending',
      cancelReason: json['cancelReason'] ?? '',
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      shippingFee: (json['shippingFee'] ?? 16000).toDouble(),
      serviceFee: (json['serviceFee'] ?? 3000).toDouble(),
      discountAmount: (json['discountAmount'] ?? 0).toDouble(),
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      paymentMethod: json['paymentMethod'] ?? 'cash',
      paymentStatus: (json['paymentStatus'] ?? 'pending').toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
