import '../models/order_model.dart';

abstract class OrderListState {
  const OrderListState();
}

class OrderListInitial extends OrderListState {
  const OrderListInitial();
}

class OrderListLoading extends OrderListState {
  const OrderListLoading();
}

class OrderListLoaded extends OrderListState {
  final List<OrderModel> allOrders;
  final int selectedTabIndex; // 0: Đang giao, 1: Lịch sử đơn cũ
  final String searchQuery;

  const OrderListLoaded({
    required this.allOrders,
    this.selectedTabIndex = 1, // Mặc định mở tab "Lịch sử đơn cũ" giống hình
    this.searchQuery = '',
  });

  // Đơn đang xử lý / đang giao
  List<OrderModel> get deliveringOrders => allOrders
      .where((o) =>
          o.status == 'pending' ||
          o.status == 'preparing' ||
          o.status == 'delivering')
      .toList();

  // Đơn lịch sử (hoàn thành hoặc đã hủy)
  List<OrderModel> get historyOrders =>
      allOrders.where((o) => o.status == 'completed' || o.status == 'cancelled').toList();

  // Danh sách hiển thị theo tab đã chọn và từ khóa tìm kiếm
  List<OrderModel> get displayedOrders {
    final baseList = selectedTabIndex == 0 ? deliveringOrders : historyOrders;
    if (searchQuery.trim().isEmpty) return baseList;

    final q = searchQuery.toLowerCase().trim();
    return baseList.where((o) {
      final nameMatch = o.restaurantName.toLowerCase().contains(q);
      final itemsMatch = o.itemsSummary.toLowerCase().contains(q);
      final idMatch = o.id.toLowerCase().contains(q);
      return nameMatch || itemsMatch || idMatch;
    }).toList();
  }

  int get deliveringCount => deliveringOrders.length;
  int get historyCount => historyOrders.length;

  OrderListLoaded copyWith({
    List<OrderModel>? allOrders,
    int? selectedTabIndex,
    String? searchQuery,
  }) {
    return OrderListLoaded(
      allOrders: allOrders ?? this.allOrders,
      selectedTabIndex: selectedTabIndex ?? this.selectedTabIndex,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class OrderListError extends OrderListState {
  final String message;
  const OrderListError(this.message);
}
