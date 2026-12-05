import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_brand_logo.dart';
import '../../main_shell/presentation/main_shell_screen.dart';
import '../../order/presentation/payment_qr_screen.dart';
import '../../profile/cubit/profile_cubit.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';
import 'widgets/cart_delivery_address_card.dart';
import 'widgets/cart_dialogs.dart';
import 'widgets/cart_item_card.dart';
import 'widgets/cart_order_summary_card.dart';
import 'widgets/cart_voucher_and_payment_section.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        // Nếu giỏ hàng chưa chọn địa chỉ mà Sổ địa chỉ đã có sẵn, tự điền địa chỉ mặc định
        final savedAddresses = context.watch<ProfileCubit>().state.addresses;
        if (state.deliveryAddress.isEmpty && savedAddresses.isNotEmpty) {
          final defaultAddr = savedAddresses.firstWhere(
            (a) => a.isDefault,
            orElse: () => savedAddresses.first,
          );
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              context.read<CartCubit>().updateDeliveryAddress(
                    address: defaultAddr.address,
                    tag: defaultAddr.title,
                    note: defaultAddr.note,
                  );
            }
          });
        }
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0.5,
            leadingWidth: 54,
            leading: const Padding(
              padding: EdgeInsets.only(left: 16, top: 10, bottom: 10),
              child: AppBrandLogo(),
            ),
            title: const Text(
              'Giỏ Hàng',
              style: TextStyle(
                color: AppColors.textMain,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            centerTitle: false,
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.textMain,
                  size: 24,
                ),
                onPressed: () {},
              ),
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryRust,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      CartDeliveryAddressCard(
                        address: state.deliveryAddress,
                        note: state.deliveryNote,
                        tag: state.addressTag,
                        onAddressChange:
                            () => CartDialogs.showAddressPickerSheet(context),
                      ),
                      const SizedBox(height: 14),

                      // 3. Khối "Món đã chọn"
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.border,
                            width: 1.1,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x06000000),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Header "Món đã chọn (2) - Thêm món khác"
                            Row(
                              children: [
                                const Text(
                                  'Món đã chọn',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textMain,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFECE5),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${state.totalItemCount}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryRust,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                GestureDetector(
                                  onTap: () {
                                    final shell = MainShellScreen.of(context);
                                    if (shell != null) {
                                      shell.switchTab(0);
                                    } else {
                                      Navigator.maybePop(context);
                                    }
                                  },
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.add_circle_outline_rounded,
                                        size: 15,
                                        color: AppColors.primaryRust,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Thêm món khác',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryRust,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 20, color: AppColors.border),

                            // Danh sách các món trong giỏ
                            if (state.items.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child: Text(
                                  'Giỏ hàng của bạn đang trống',
                                  style: TextStyle(color: AppColors.textSub),
                                ),
                              )
                            else
                              ...state.items.map(
                                (item) => CartItemCard(
                                  item: item,
                                  onIncrement:
                                      () => context
                                          .read<CartCubit>()
                                          .incrementQuantity(item.id),
                                  onDecrement:
                                      () => context
                                          .read<CartCubit>()
                                          .decrementQuantity(item.id),
                                ),
                              ),
                            const SizedBox(height: 6),

                            // Checkbox: Lấy dụng cụ ăn (muỗng, nĩa, đũa)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.restaurant_rounded,
                                    size: 16,
                                    color: AppColors.primaryRust,
                                  ),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Text(
                                      'Lấy dụng cụ ăn (muỗng, nĩa, đũa)',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.textMain,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: Checkbox(
                                      value: state.needCutlery,
                                      activeColor: AppColors.primaryRust,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      onChanged:
                                          (val) => context
                                              .read<CartCubit>()
                                              .toggleCutlery(val),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 4. Khuyến mãi voucher & Phương thức thanh toán
                      CartVoucherAndPaymentSection(
                        voucher: state.appliedVoucher,
                        paymentMethod: state.paymentMethod,
                        onVoucherChangeTap:
                            () => CartDialogs.showVoucherInputSheet(context),
                        onPaymentMethodTap:
                            () => CartDialogs.showPaymentMethodSheet(
                              context,
                              state.paymentMethod,
                            ),
                      ),
                      const SizedBox(height: 14),

                      // 5. Chi tiết thanh toán
                      CartOrderSummaryCard(state: state),
                      const SizedBox(height: 14),

                      // 6. Cam kết giao hàng
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.verified_user_outlined,
                            size: 14,
                            color: AppColors.primaryRust,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Đảm bảo món ăn nóng hổi & bồi hoàn 100% nếu giao chậm',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSub,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // 7. Nút ĐẶT ĐƠN HÀNG cố định dưới cùng
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: AppColors.border, width: 1),
                  ),
                ),
                child: SafeArea(
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryRust,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                      onPressed:
                          (state.items.isEmpty || state.isPlacingOrder)
                              ? null
                              : () async {
                                if (state.deliveryAddress.trim().isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Vui lòng chọn hoặc thêm địa chỉ giao hàng!',
                                      ),
                                      backgroundColor: Colors.redAccent,
                                    ),
                                  );
                                  CartDialogs.showAddressPickerSheet(context);
                                  return;
                                }
                                final createdOrder = await context
                                    .read<CartCubit>()
                                    .placeOrder(
                                      address: state.deliveryAddress,
                                      addressTag: state.addressTag,
                                      addressNote: state.deliveryNote,
                                      paymentMethod: state.paymentMethod,
                                    );
                                if (!context.mounted) return;
                                if (createdOrder != null) {
                                  if (createdOrder.paymentMethod != 'cash') {
                                    await Navigator.push<bool>(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => PaymentQrScreen(
                                          order: createdOrder,
                                        ),
                                      ),
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Đặt đơn hàng thành công!',
                                        ),
                                        backgroundColor: Color(0xFF16A34A),
                                      ),
                                    );
                                  }
                                  if (context.mounted) {
                                    MainShellScreen.of(context)?.switchTab(1);
                                  }
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Đặt đơn thất bại, vui lòng đăng nhập hoặc thử lại',
                                      ),
                                      backgroundColor: Colors.redAccent,
                                    ),
                                  );
                                }
                              },
                      child: Row(
                        children: [
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.cloud_done_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'ĐẶT ĐƠN HÀNG',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            CurrencyFormatter.formatVnd(state.grandTotal),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
