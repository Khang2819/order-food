import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/socket_service.dart';
import '../data/order_repository.dart';
import '../models/order_model.dart';
import 'order_list_state.dart';

class OrderListCubit extends Cubit<OrderListState> {
  final OrderRepository _orderRepository;
  StreamSubscription<Map<String, dynamic>>? _orderUpdatedSub;

  OrderListCubit({OrderRepository? orderRepository})
      : _orderRepository = orderRepository ?? OrderRepository(),
        super(const OrderListInitial()) {
    SocketService.instance.connect();
    _orderUpdatedSub = SocketService.instance.onOrderUpdated.listen((data) {
      if (isClosed || state is! OrderListLoaded) return;
      final updatedOrder = OrderModel.fromJson(data);
      if (updatedOrder.id.isEmpty) return;

      final currentState = state as OrderListLoaded;
      final updatedList =
          currentState.allOrders
              .map((o) => o.id == updatedOrder.id ? updatedOrder : o)
              .toList();
      emit(currentState.copyWith(allOrders: updatedList));
    });
  }

  @override
  Future<void> close() {
    _orderUpdatedSub?.cancel();
    return super.close();
  }

  Future<void> fetchOrders() async {
    emit(const OrderListLoading());
    try {
      final orders = await _orderRepository.getMyOrders();
      emit(OrderListLoaded(allOrders: orders, selectedTabIndex: 1));
    } catch (e) {
      emit(OrderListError(e.toString()));
    }
  }

  void switchTab(int tabIndex) {
    if (state is OrderListLoaded) {
      final currentState = state as OrderListLoaded;
      emit(currentState.copyWith(selectedTabIndex: tabIndex));
    }
  }

  void searchOrders(String query) {
    if (state is OrderListLoaded) {
      final currentState = state as OrderListLoaded;
      emit(currentState.copyWith(searchQuery: query));
    }
  }

  Future<bool> hideOrder(String orderId) async {
    if (state is! OrderListLoaded) return false;
    final currentState = state as OrderListLoaded;
    final ok = await _orderRepository.hideOrder(orderId);
    if (ok) {
      final updated =
          currentState.allOrders.where((o) => o.id != orderId).toList();
      emit(currentState.copyWith(allOrders: updated));
    }
    return ok;
  }
}
