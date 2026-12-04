import '../../order/models/order_model.dart';

abstract class AdminOrdersState {
  const AdminOrdersState();
}

class AdminOrdersInitial extends AdminOrdersState {
  const AdminOrdersInitial();
}

class AdminOrdersLoading extends AdminOrdersState {
  const AdminOrdersLoading();
}

class AdminOrdersLoaded extends AdminOrdersState {
  final List<OrderModel> orders;
  final String selectedStatus; // 'all', 'pending', 'preparing', 'delivering', 'completed'
  final String? updatingOrderId;
  final bool autoAcceptOrders;

  const AdminOrdersLoaded({
    required this.orders,
    this.selectedStatus = 'all',
    this.updatingOrderId,
    this.autoAcceptOrders = false,
  });

  List<OrderModel> get filteredOrders {
    if (selectedStatus == 'all') return orders;
    return orders.where((o) => o.status == selectedStatus).toList();
  }

  AdminOrdersLoaded copyWith({
    List<OrderModel>? orders,
    String? selectedStatus,
    String? updatingOrderId,
    bool clearUpdating = false,
    bool? autoAcceptOrders,
  }) {
    return AdminOrdersLoaded(
      orders: orders ?? this.orders,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      updatingOrderId:
          clearUpdating ? null : (updatingOrderId ?? this.updatingOrderId),
      autoAcceptOrders: autoAcceptOrders ?? this.autoAcceptOrders,
    );
  }
}

class AdminOrdersError extends AdminOrdersState {
  final String message;
  const AdminOrdersError(this.message);
}
