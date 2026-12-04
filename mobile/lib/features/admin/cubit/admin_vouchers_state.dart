abstract class AdminVouchersState {
  const AdminVouchersState();
}

class AdminVouchersInitial extends AdminVouchersState {
  const AdminVouchersInitial();
}

class AdminVouchersLoading extends AdminVouchersState {
  const AdminVouchersLoading();
}

class AdminVouchersLoaded extends AdminVouchersState {
  final List<Map<String, dynamic>> vouchers;
  final bool isSubmitting;

  const AdminVouchersLoaded({
    this.vouchers = const [],
    this.isSubmitting = false,
  });

  AdminVouchersLoaded copyWith({
    List<Map<String, dynamic>>? vouchers,
    bool? isSubmitting,
  }) {
    return AdminVouchersLoaded(
      vouchers: vouchers ?? this.vouchers,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class AdminVouchersCreateSuccess extends AdminVouchersState {
  const AdminVouchersCreateSuccess();
}

class AdminVouchersError extends AdminVouchersState {
  final String message;
  const AdminVouchersError(this.message);
}
