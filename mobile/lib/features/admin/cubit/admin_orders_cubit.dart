import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/admin_repository.dart';
import 'admin_orders_state.dart';

class AdminOrdersCubit extends Cubit<AdminOrdersState> {
  final AdminRepository _adminRepository;
  Timer? _autoAcceptTimer;

  AdminOrdersCubit({AdminRepository? adminRepository})
      : _adminRepository = adminRepository ?? AdminRepository(),
        super(const AdminOrdersInitial());

  @override
  Future<void> close() {
    _autoAcceptTimer?.cancel();
    return super.close();
  }

  Future<void> loadOrders() async {
    final prevAuto =
        state is AdminOrdersLoaded ? (state as AdminOrdersLoaded).autoAcceptOrders : false;
    final prevTab =
        state is AdminOrdersLoaded ? (state as AdminOrdersLoaded).selectedStatus : 'all';

    emit(const AdminOrdersLoading());
    try {
      var orders = await _adminRepository.fetchAdminOrders();
      if (prevAuto) {
        orders = await _autoAcceptPendingOrders(orders);
      }
      emit(AdminOrdersLoaded(
        orders: orders,
        selectedStatus: prevTab,
        autoAcceptOrders: prevAuto,
      ));
    } catch (e) {
      emit(AdminOrdersError(e.toString()));
    }
  }

  void filterByStatus(String status) {
    if (state is AdminOrdersLoaded) {
      emit((state as AdminOrdersLoaded).copyWith(selectedStatus: status));
    }
  }

  Future<void> toggleAutoAccept(bool enabled) async {
    if (state is! AdminOrdersLoaded) return;
    final current = state as AdminOrdersLoaded;
    emit(current.copyWith(autoAcceptOrders: enabled));

    _autoAcceptTimer?.cancel();
    if (enabled) {
      // Tự động nhận ngay các đơn đang 'pending' và tự kiểm tra mỗi 15 giây
      final updated = await _autoAcceptPendingOrders(current.orders);
      if (!isClosed && state is AdminOrdersLoaded) {
        emit((state as AdminOrdersLoaded).copyWith(orders: updated));
      }
      _autoAcceptTimer = Timer.periodic(const Duration(seconds: 15), (_) async {
        if (state is AdminOrdersLoaded &&
            (state as AdminOrdersLoaded).autoAcceptOrders) {
          final fresh = await _adminRepository.fetchAdminOrders();
          final accepted = await _autoAcceptPendingOrders(fresh);
          if (!isClosed && state is AdminOrdersLoaded) {
            emit((state as AdminOrdersLoaded).copyWith(orders: accepted));
          }
        }
      });
    }
  }

  Future<dynamic> _autoAcceptPendingOrders(orders) async {
    final pendingList = orders.where((o) => o.status == 'pending').toList();
    if (pendingList.isEmpty) return orders;

    bool anyUpdated = false;
    for (final order in pendingList) {
      final err = await _adminRepository.updateOrderStatus(order.id, 'preparing');
      if (err == null) anyUpdated = true;
    }
    if (anyUpdated) {
      return await _adminRepository.fetchAdminOrders();
    }
    return orders;
  }

  Future<String?> updateStatus(
    String orderId,
    String newStatus, {
    String? cancelReason,
  }) async {
    if (state is! AdminOrdersLoaded) return null;
    final current = state as AdminOrdersLoaded;
    emit(current.copyWith(updatingOrderId: orderId));

    final err = await _adminRepository.updateOrderStatus(
      orderId,
      newStatus,
      cancelReason: cancelReason,
    );

    if (err == null) {
      final freshOrders = await _adminRepository.fetchAdminOrders();
      emit(
        AdminOrdersLoaded(
          orders: freshOrders,
          selectedStatus: current.selectedStatus,
          autoAcceptOrders: current.autoAcceptOrders,
        ),
      );
      return null;
    }

    emit(current.copyWith(clearUpdating: true));
    return err;
  }
}
