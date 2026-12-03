import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../profile/cubit/profile_cubit.dart';
import '../../cubit/cart_cubit.dart';

class CartDialogs {
  static void showAddressPickerSheet(BuildContext context) {
    final addresses = context.read<ProfileCubit>().state.addresses;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chọn địa chỉ giao hàng',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textMain,
              ),
            ),
            const SizedBox(height: 12),
            if (addresses.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Chưa có địa chỉ nào trong sổ địa chỉ. Hãy thêm ở mục Tài khoản.',
                  style: TextStyle(color: AppColors.textSub),
                ),
              )
            else
              ...addresses.map(
                (addr) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.primaryRust,
                  ),
                  title: Text(
                    addr.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    addr.address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () {
                    context.read<CartCubit>().updateDeliveryAddress(
                          address: addr.address,
                          tag: addr.title,
                          note: addr.note,
                        );
                    Navigator.pop(ctx);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  static void showVoucherInputSheet(BuildContext context) {
    final codeCtrl = TextEditingController();
    bool isLoading = false;
    String? errorMsg;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Nhập mã giảm giá',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textMain,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      context.read<CartCubit>().removeVoucher();
                      Navigator.pop(ctx);
                    },
                    child: const Text(
                      'Gỡ mã',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: codeCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  hintText: 'VD: BEPVIET20, FREESHIP...',
                  errorText: errorMsg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryRust,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (codeCtrl.text.trim().isEmpty) return;
                          setSheetState(() {
                            isLoading = true;
                            errorMsg = null;
                          });
                          final err = await context
                              .read<CartCubit>()
                              .applyVoucherCode(codeCtrl.text);
                          if (!ctx.mounted) return;
                          if (err == null) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Áp dụng mã giảm giá thành công!'),
                                backgroundColor: Color(0xFF16A34A),
                              ),
                            );
                          } else {
                            setSheetState(() {
                              isLoading = false;
                              errorMsg = err;
                            });
                          }
                        },
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Áp dụng mã',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void showPaymentMethodSheet(
    BuildContext context,
    String currentMethod,
  ) {
    final methods = [
      'Ví MoMo',
      'Tiền mặt (COD)',
      'ZaloPay',
      'VietQR / Thẻ quốc tế',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chọn phương thức thanh toán',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textMain,
              ),
            ),
            const SizedBox(height: 12),
            ...methods.map(
              (m) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  m == 'Tiền mặt (COD)'
                      ? Icons.payments_outlined
                      : Icons.account_balance_wallet_outlined,
                  color: AppColors.primaryRust,
                ),
                title: Text(
                  m,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                trailing: currentMethod == m
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.primaryRust,
                      )
                    : null,
                onTap: () {
                  context.read<CartCubit>().updatePaymentMethod(m);
                  Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
