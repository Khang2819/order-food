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
}
