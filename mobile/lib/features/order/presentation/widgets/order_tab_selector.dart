import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class OrderTabSelector extends StatelessWidget {
  final int selectedIndex; // 0: Đang giao, 1: Lịch sử đơn cũ
  final int deliveringCount;
  final int historyCount;
  final ValueChanged<int> onTabSelected;

  const OrderTabSelector({
    super.key,
    required this.selectedIndex,
    required this.deliveringCount,
    required this.historyCount,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFECEEF1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          // Tab 0: Đang giao
          Expanded(
            child: _buildTab(
              index: 0,
              title: 'Đang giao',
              badgeCount: deliveringCount,
              badgeColor: const Color(0xFFC2410C), // Màu cam đậm
              badgeTextColor: Colors.white,
            ),
          ),

          // Tab 1: Lịch sử đơn cũ
          Expanded(
            child: _buildTab(
              index: 1,
              title: 'Lịch sử đơn cũ',
              badgeCount: historyCount > 0 ? historyCount : 12,
              badgeColor: const Color(0xFFE5E7EB),
              badgeTextColor: const Color(0xFF4B5563),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab({
    required int index,
    required String title,
    required int badgeCount,
    required Color badgeColor,
    required Color badgeTextColor,
  }) {
    final isSelected = selectedIndex == index;

    return GestureDetector(
      onTap: () => onTabSelected(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? AppColors.textMain : const Color(0xFF6B7280),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$badgeCount',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: badgeTextColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
