class VoucherModel {
  final String code;
  final String title;
  final double discountAmount;
  final double minOrder;

  const VoucherModel({
    required this.code,
    required this.title,
    required this.discountAmount,
    this.minOrder = 0,
  });
}
