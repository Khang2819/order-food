import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class OrderQuickReorderBanner extends StatelessWidget {
  final VoidCallback? onReorderTap;

  const OrderQuickReorderBanner({
    super.key,
    this.onReorderTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFECE5),
            Color(0xFFFFDFD4),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFFD5C6), width: 1.1),
      ),
      child: Row(
        children: [
          // Bên trái: Tag + Câu khẩu hiệu
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFDDD0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '🔥',
                        style: TextStyle(fontSize: 10),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Bữa trưa yêu thích',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryRust,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Đặt lại món ăn gần nhất chỉ\nvới 1 chạm?',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textMain,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),

          // Bên phải: Nút tròn bo góc màu cam đất
          GestureDetector(
            onTap: onReorderTap,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primaryRust,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x208B3A1C),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.replay_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
