class TopSellingFoodModel {
  final String id;
  final String name;
  final String image;
  final int totalSold;
  final double revenue;

  const TopSellingFoodModel({
    required this.id,
    required this.name,
    this.image = '',
    this.totalSold = 0,
    this.revenue = 0,
  });

  factory TopSellingFoodModel.fromJson(Map<String, dynamic> json) {
    return TopSellingFoodModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      totalSold: (json['totalSold'] ?? 0).toInt(),
      revenue: (json['revenue'] ?? 0).toDouble(),
    );
  }
}

class AdminOrderStatusCount {
  final int total;
  final int pending;
  final int preparing;
  final int delivering;
  final int completed;
  final int cancelled;

  const AdminOrderStatusCount({
    this.total = 0,
    this.pending = 0,
    this.preparing = 0,
    this.delivering = 0,
    this.completed = 0,
    this.cancelled = 0,
  });

  factory AdminOrderStatusCount.fromJson(Map<String, dynamic> json) {
    return AdminOrderStatusCount(
      total: (json['total'] ?? 0).toInt(),
      pending: (json['pending'] ?? 0).toInt(),
      preparing: (json['preparing'] ?? 0).toInt(),
      delivering: (json['delivering'] ?? 0).toInt(),
      completed: (json['completed'] ?? 0).toInt(),
      cancelled: (json['cancelled'] ?? 0).toInt(),
    );
  }
}

class AdminStatsModel {
  final double totalRevenue;
  final double todayRevenue;
  final int todayOrders;
  final int totalUsers;
  final int totalFoods;
  final AdminOrderStatusCount ordersByStatus;
  final List<TopSellingFoodModel> topFoods;

  const AdminStatsModel({
    this.totalRevenue = 0,
    this.todayRevenue = 0,
    this.todayOrders = 0,
    this.totalUsers = 0,
    this.totalFoods = 0,
    this.ordersByStatus = const AdminOrderStatusCount(),
    this.topFoods = const [],
  });

  factory AdminStatsModel.fromJson(Map<String, dynamic> json) {
    final rawTopFoods = (json['topFoods'] as List?) ?? [];
    return AdminStatsModel(
      totalRevenue: (json['totalRevenue'] ?? 0).toDouble(),
      todayRevenue: (json['todayRevenue'] ?? 0).toDouble(),
      todayOrders: (json['todayOrders'] ?? 0).toInt(),
      totalUsers: (json['totalUsers'] ?? 0).toInt(),
      totalFoods: (json['totalFoods'] ?? 0).toInt(),
      ordersByStatus: AdminOrderStatusCount.fromJson(
        (json['ordersByStatus'] as Map<String, dynamic>?) ?? {},
      ),
      topFoods: rawTopFoods
          .map((e) => TopSellingFoodModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
