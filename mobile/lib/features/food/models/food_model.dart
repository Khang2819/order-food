class FoodOption {
  final String id;
  final String name;
  final String description;
  final double price;

  const FoodOption({
    required this.id,
    required this.name,
    this.description = '',
    this.price = 0,
  });

  factory FoodOption.fromJson(Map<String, dynamic> json) {
    return FoodOption(
      id: (json['id'] ?? json['_id'] ?? json['name'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      price: (json['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'description': description, 'price': price};
  }
}

class FoodModel {
  final String id;
  final String name;
  final String restaurantName;
  final double price;
  final String imageUrl;
  final String description;
  final String tag;
  final double rating;
  final String ratingCount;
  final String deliveryTime;
  final String calories;
  final String secretTip;
  final String soldCount;
  final String categoryId;
  final bool isAvailable;
  final List<FoodOption> sizes;
  final List<FoodOption> toppings;

  const FoodModel({
    required this.id,
    required this.name,
    required this.restaurantName,
    required this.price,
    required this.imageUrl,
    this.description = '',
    this.tag = 'Món Bán Chạy Nhất Sài Gòn',
    this.rating = 4.9,
    this.ratingCount = '1.2k',
    this.deliveryTime = '15–20 phút',
    this.calories = '680 kcal',
    this.secretTip = 'Sườn ướp nước mắm nhĩ Phú Quốc nướng than hoa thơm lừng.',
    this.soldCount = '1.2k+ đã mua',
    this.categoryId = '',
    this.isAvailable = true,
    this.sizes = const [],
    this.toppings = const [],
  });

  factory FoodModel.fromJson(Map<String, dynamic> json) {
    // Xử lý an toàn cho category (vì backend dùng .populate('category') nên trả về Object Map chứ không phải String)
    String parsedCategoryId = '';
    if (json['category'] is Map) {
      parsedCategoryId = (json['category']['slug'] ?? json['category']['_id'] ?? '').toString();
    } else if (json['category'] != null) {
      parsedCategoryId = json['category'].toString();
    } else if (json['categoryId'] != null) {
      parsedCategoryId = json['categoryId'].toString();
    }

    // Xử lý an toàn cho sizes / size
    final rawSizes = json['sizes'] ?? json['size'];
    List<FoodOption> parsedSizes = [];
    if (rawSizes is List) {
      parsedSizes = rawSizes
          .whereType<Map<String, dynamic>>()
          .map((item) => FoodOption.fromJson(item))
          .toList();
    }

    // Xử lý an toàn cho toppings / topings
    final rawToppings = json['toppings'] ?? json['topings'];
    List<FoodOption> parsedToppings = [];
    if (rawToppings is List) {
      parsedToppings = rawToppings
          .whereType<Map<String, dynamic>>()
          .map((item) => FoodOption.fromJson(item))
          .toList();
    }

    return FoodModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      restaurantName: (json['restaurantName'] ?? 'Quán ngon chuẩn vị').toString(),
      price: (json['price'] ?? 0).toDouble(),
      imageUrl: (json['imageUrl'] ?? json['image'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      tag: (json['tag'] ?? 'Món Bán Chạy Nhất').toString(),
      rating: (json['rating'] ?? 4.9).toDouble(),
      ratingCount: (json['ratingCount'] ?? '1.2k').toString(),
      deliveryTime: (json['deliveryTime'] ?? '15–20 phút').toString(),
      calories: (json['calories'] ?? '680 kcal').toString(),
      secretTip: (json['secretTip'] ?? 'Chế biến tươi mới mỗi ngày, gia vị đậm đà thơm ngon.').toString(),
      soldCount: (json['soldCount'] ?? '1.2k+ đã mua').toString(),
      categoryId: parsedCategoryId,
      isAvailable: json['isAvailable'] ?? true,
      sizes: parsedSizes,
      toppings: parsedToppings,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'restaurantName': restaurantName,
      'price': price,
      'imageUrl': imageUrl,
      'description': description,
      'tag': tag,
      'rating': rating,
      'ratingCount': ratingCount,
      'deliveryTime': deliveryTime,
      'calories': calories,
      'secretTip': secretTip,
      'soldCount': soldCount,
      'categoryId': categoryId,
      'isAvailable': isAvailable,
      'sizes': sizes.map((item) => item.toJson()).toList(),
      'toppings': toppings.map((item) => item.toJson()).toList(),
    };
  }
}
