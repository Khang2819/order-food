import '../models/cart_item_model.dart';
import '../models/voucher_model.dart';

class CartState {
  final List<CartItemModel> items;
  final VoucherModel? appliedVoucher;
  final bool needCutlery; // Lấy dụng cụ ăn (muỗng, nĩa, đũa)
  final String deliveryAddress;
  final String deliveryNote;
  final String addressTag; // Công ty, Nhà riêng
  final String paymentMethod; // Ví MoMo, Tiền mặt,...
  final double shippingFee;
  final double serviceFee;
  final bool isPlacingOrder;

  const CartState({
    this.items = const [],
    this.appliedVoucher,
    this.needCutlery = true,
    this.deliveryAddress = '123 Nguyễn Huệ, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh',
    this.deliveryNote = 'Gặp lễ tân tòa nhà A (gọi trước 5 phút)',
    this.addressTag = 'Công ty',
    this.paymentMethod = 'Ví MoMo',
    this.shippingFee = 16000,
    this.serviceFee = 3000,
    this.isPlacingOrder = false,
  });

  // Tổng số lượng món
  int get totalItemCount => items.fold(0, (sum, item) => sum + item.quantity);

  // Tạm tính
  double get subtotal => items.fold(0, (sum, item) => sum + item.totalPrice);

  // Số tiền được giảm từ voucher
  double get discountAmount => appliedVoucher != null ? appliedVoucher!.discountAmount : 0;

  // Tổng cộng thanh toán = Tạm tính + Phí giao hàng + Phí dịch vụ - Giảm giá
  double get grandTotal {
    final total = subtotal + shippingFee + serviceFee - discountAmount;
    return total > 0 ? total : 0;
  }

  CartState copyWith({
    List<CartItemModel>? items,
    VoucherModel? appliedVoucher,
    bool clearVoucher = false,
    bool? needCutlery,
    String? deliveryAddress,
    String? deliveryNote,
    String? addressTag,
    String? paymentMethod,
    double? shippingFee,
    double? serviceFee,
    bool? isPlacingOrder,
  }) {
    return CartState(
      items: items ?? this.items,
      appliedVoucher: clearVoucher ? null : (appliedVoucher ?? this.appliedVoucher),
      needCutlery: needCutlery ?? this.needCutlery,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      deliveryNote: deliveryNote ?? this.deliveryNote,
      addressTag: addressTag ?? this.addressTag,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      shippingFee: shippingFee ?? this.shippingFee,
      serviceFee: serviceFee ?? this.serviceFee,
      isPlacingOrder: isPlacingOrder ?? this.isPlacingOrder,
    );
  }
}
