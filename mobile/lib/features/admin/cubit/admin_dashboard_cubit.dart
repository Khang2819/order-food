import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/socket_service.dart';
import '../data/admin_repository.dart';
import 'admin_dashboard_state.dart';

class AdminDashboardCubit extends Cubit<AdminDashboardState> {
  final AdminRepository _adminRepository;
  StreamSubscription<Map<String, dynamic>>? _newOrderSub;
  StreamSubscription<Map<String, dynamic>>? _orderUpdatedSub;

  AdminDashboardCubit({AdminRepository? adminRepository})
      : _adminRepository = adminRepository ?? AdminRepository(),
        super(const AdminDashboardInitial()) {
    _initRealtimeListeners();
  }

  void _initRealtimeListeners() {
    SocketService.instance.connect();
    _newOrderSub = SocketService.instance.onNewOrder.listen((_) {
      _silentRefresh();
    });
    _orderUpdatedSub = SocketService.instance.onOrderUpdated.listen((_) {
      _silentRefresh();
    });
  }

  Future<void> _silentRefresh() async {
    if (isClosed) return;
    try {
      final stats = await _adminRepository.fetchDashboardStats();
      if (!isClosed) {
        emit(AdminDashboardLoaded(stats));
      }
    } catch (_) {}
  }

  Future<void> loadDashboard() async {
    emit(const AdminDashboardLoading());
    try {
      final stats = await _adminRepository.fetchDashboardStats();
      emit(AdminDashboardLoaded(stats));
    } catch (e) {
      emit(AdminDashboardError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _newOrderSub?.cancel();
    _orderUpdatedSub?.cancel();
    return super.close();
  }
}
