import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class OrderHeaderAndSearch extends StatelessWidget {
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onFilterTap;

  const OrderHeaderAndSearch({
    super.key,
    this.onSearchChanged,
    this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Overline "THỰC ĐƠN QUEN THUỘC"
        const Text(
          'THỰC ĐƠN QUEN THUỘC',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryRust,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 4),

        // 2. Tiêu đề "Đơn Hàng Của Bạn" + Nút Bộ Lọc
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Đơn Hàng Của Bạn',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppColors.textMain,
                letterSpacing: -0.5,
              ),
            ),
            GestureDetector(
              onTap: onFilterTap,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey.shade200, width: 1),
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  size: 19,
                  color: AppColors.textMain,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 3. Ô tìm kiếm đơn hàng
        Container(
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1.1),
          ),
          child: TextField(
            onChanged: onSearchChanged,
            style: const TextStyle(fontSize: 13.5, color: AppColors.textMain),
            decoration: InputDecoration(
              hintText: 'Tìm món, quán hoặc mã đơn hàng...',
              hintStyle: const TextStyle(
                fontSize: 13,
                color: Color(0xFF9CA3AF),
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: Color(0xFF9CA3AF),
                size: 20,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ],
    );
  }
}
