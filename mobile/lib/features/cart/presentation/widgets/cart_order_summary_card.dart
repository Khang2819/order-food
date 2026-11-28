import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../cubit/cart_state.dart';

class CartOrderSummaryCard extends StatelessWidget {
  final CartState state;

  const CartOrderSummaryCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border, width: 1.1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chi tiết thanh toán',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textMain,
            ),
          ),
          const SizedBox(height: 12),

          // Tạm tính
          _buildRow('Tạm tính', CurrencyFormatter.formatVnd(state.subtotal)),
          const SizedBox(height: 8),

          // Phí giao hàng
          _buildRow(
            'Phí giao hàng (2.4 km)',
            CurrencyFormatter.formatVnd(state.shippingFee),
            showInfoIcon: true,
          ),
          const SizedBox(height: 8),

          // Giảm giá voucher (màu đỏ cam)
          if (state.discountAmount > 0) ...[
            _buildRow(
              'Giảm giá voucher',
              '-${CurrencyFormatter.formatVnd(state.discountAmount)}',
              isDiscount: true,
              showVoucherIcon: true,
            ),
            const SizedBox(height: 8),
          ],

          // Phí dịch vụ
          _buildRow(
            'Phí dịch vụ',
            CurrencyFormatter.formatVnd(state.serviceFee),
          ),
          const Divider(height: 24, color: AppColors.border),

          // Tổng cộng thanh toán
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Tổng cộng thanh toán',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textMain,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Đã bao gồm VAT',
                    style: TextStyle(fontSize: 11.5, color: AppColors.textHint),
                  ),
                ],
              ),
              Text(
                CurrencyFormatter.formatVnd(state.grandTotal),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textMain,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    String label,
    String value, {
    bool isDiscount = false,
    bool showInfoIcon = false,
    bool showVoucherIcon = false,
  }) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textSub),
        ),
        if (showInfoIcon) ...[
          const SizedBox(width: 4),
          const Icon(
            Icons.info_outline_rounded,
            size: 14,
            color: AppColors.textHint,
          ),
        ],
        if (showVoucherIcon) ...[
          const SizedBox(width: 4),
          const Icon(
            Icons.local_offer_outlined,
            size: 13,
            color: AppColors.primaryRust,
          ),
        ],
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: isDiscount ? AppColors.primaryRust : AppColors.textMain,
          ),
        ),
      ],
    );
  }
}
