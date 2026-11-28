import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/order_repository.dart';
import 'order_list_state.dart';

class OrderListCubit extends Cubit<OrderListState> {
  final OrderRepository _orderRepository;

  OrderListCubit({OrderRepository? orderRepository})
      : _orderRepository = orderRepository ?? OrderRepository(),
        super(const OrderListInitial());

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
}
