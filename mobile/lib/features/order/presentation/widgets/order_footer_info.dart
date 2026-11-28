import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class OrderFooterInfo extends StatelessWidget {
  final int count;

  const OrderFooterInfo({
    super.key,
    this.count = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          // Icon đồng hồ
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Color(0xFFE5E7EB),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.access_time_rounded,
                size: 20,
                color: Color(0xFF6B7280),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Thông báo
          Text(
            'Bạn đã xem hết $count đơn hàng gần nhất',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.textMain,
            ),
          ),
          const SizedBox(height: 4),

          // Mô tả phụ
          const Text(
            'Các món ngon trước đó vẫn được lưu an toàn trong kho dữ liệu.',
            style: TextStyle(
              fontSize: 11.5,
              color: AppColors.textSub,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
