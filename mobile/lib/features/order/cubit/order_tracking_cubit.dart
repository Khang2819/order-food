import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/order_repository.dart';
import 'order_tracking_state.dart';

class OrderTrackingCubit extends Cubit<OrderTrackingState> {
  final OrderRepository _orderRepository;

  OrderTrackingCubit({OrderRepository? orderRepository})
      : _orderRepository = orderRepository ?? OrderRepository(),
        super(const OrderTrackingInitial());

  Future<void> cancelOrder(String orderId, {String reason = ''}) async {
    emit(const OrderTrackingCancelling());
    try {
      final ok = await _orderRepository.cancelOrder(orderId, reason: reason);
      if (ok) {
        emit(const OrderTrackingCancelSuccess());
      } else {
        emit(const OrderTrackingError('Không thể hủy đơn hàng này'));
      }
    } catch (_) {
      emit(const OrderTrackingError('Lỗi kết nối khi hủy đơn hàng'));
    }
  }
}
