import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/admin_repository.dart';
import 'admin_vouchers_state.dart';

class AdminVouchersCubit extends Cubit<AdminVouchersState> {
  final AdminRepository _adminRepository;

  AdminVouchersCubit({AdminRepository? adminRepository})
      : _adminRepository = adminRepository ?? AdminRepository(),
        super(const AdminVouchersInitial());

  Future<void> loadVouchers() async {
    emit(const AdminVouchersLoading());
    try {
      final list = await _adminRepository.fetchVouchers();
      emit(AdminVouchersLoaded(vouchers: list));
    } catch (e) {
      emit(AdminVouchersError(e.toString()));
    }
  }

  Future<String?> createVoucher(Map<String, dynamic> payload) async {
    final prevVouchers = state is AdminVouchersLoaded
        ? (state as AdminVouchersLoaded).vouchers
        : <Map<String, dynamic>>[];

    emit(AdminVouchersLoaded(vouchers: prevVouchers, isSubmitting: true));
    final errorMsg = await _adminRepository.createVoucher(payload);

    if (errorMsg == null) {
      emit(const AdminVouchersCreateSuccess());
      return null;
    }

    emit(AdminVouchersLoaded(vouchers: prevVouchers, isSubmitting: false));
    return errorMsg;
  }

  Future<String?> toggleVoucherActive(Map<String, dynamic> voucher) async {
    final id = (voucher['_id'] ?? voucher['id'] ?? '').toString();
    if (id.isEmpty) return 'Không tìm thấy mã giảm giá';
    final currentActive = voucher['isActive'] != false;
    final err = await _adminRepository.updateVoucher(
      id,
      {'isActive': !currentActive},
    );
    if (err == null) {
      await loadVouchers();
    }
    return err;
  }

  Future<String?> deleteVoucher(String voucherId) async {
    final err = await _adminRepository.deleteVoucher(voucherId);
    if (err == null) {
      await loadVouchers();
    }
    return err;
  }
}
