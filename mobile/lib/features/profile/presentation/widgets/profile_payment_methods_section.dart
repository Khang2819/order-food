import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class ProfilePaymentMethodsSection extends StatelessWidget {
  final VoidCallback? onManageTap;
  final VoidCallback? onMomoTap;
  final VoidCallback? onCardTap;

  const ProfilePaymentMethodsSection({
    super.key,
    this.onManageTap,
    this.onMomoTap,
    this.onCardTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Tiêu đề "Phương thức thanh toán - Quản lý >"
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: const [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 19,
                  color: AppColors.primaryRust,
                ),
                SizedBox(width: 6),
                Text(
                  'Phương thức thanh toán',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textMain,
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: onManageTap,
              child: const Row(
                children: [
                  Text(
                    'Quản lý',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryRust,
                    ),
                  ),
                  SizedBox(width: 2),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: AppColors.primaryRust,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 2. Thẻ Ví MoMo (Đã liên kết + số dư)
        GestureDetector(
          onTap: onMomoTap,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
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
            child: Row(
              children: [
                // Icon MoMo bo góc hồng
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDE8EF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.account_balance_wallet_outlined,
                      color: Color(0xFFD82D8B),
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Tên ví, tag "Đã liên kết", số dư
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Ví MoMo',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textMain,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFFD97706),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'Đã liên kết',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFD97706),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Số dư: 450.000đ',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSub,
                        ),
                      ),
                    ],
                  ),
                ),

                // Icon tick tròn xanh
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primaryRust,
                  size: 20,
                ),
              ],
            ),
          ),
        ),

        // 3. Thẻ VietQR / Thẻ quốc tế
        GestureDetector(
          onTap: onCardTap,
          child: Container(
            padding: const EdgeInsets.all(14),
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
            child: Row(
              children: [
                // Icon thẻ ngân hàng xanh nhạt
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.credit_card_rounded,
                      color: Color(0xFF2563EB),
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Tên thẻ & số đuôi
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'VietQR / Thẻ quốc tế',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textMain,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Visa •••• 8824 & VietQR Napas',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSub,
                        ),
                      ),
                    ],
                  ),
                ),

                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSub,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
