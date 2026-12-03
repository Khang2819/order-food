import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class AdminQuickActionsSection extends StatelessWidget {
  final VoidCallback onOrdersTap;
  final VoidCallback onFoodsTap;
  final VoidCallback onVouchersTap;
  final VoidCallback onUsersTap;

  const AdminQuickActionsSection({
    super.key,
    required this.onOrdersTap,
    required this.onFoodsTap,
    required this.onVouchersTap,
    required this.onUsersTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quản lý nhanh',
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
            color: AppColors.textMain,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionBtn(
                icon: Icons.receipt_long_rounded,
                label: 'Duyệt đơn',
                color: const Color(0xFFD97706),
                bgColor: const Color(0xFFFEF3C7),
                onTap: onOrdersTap,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildActionBtn(
                icon: Icons.restaurant_menu_rounded,
                label: 'Thực đơn',
                color: AppColors.primaryRust,
                bgColor: const Color(0xFFFFECE5),
                onTap: onFoodsTap,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildActionBtn(
                icon: Icons.confirmation_number_outlined,
                label: 'Voucher',
                color: const Color(0xFF16A34A),
                bgColor: const Color(0xFFE8F8EE),
                onTap: onVouchersTap,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildActionBtn(
                icon: Icons.people_outline_rounded,
                label: 'Khách hàng',
                color: const Color(0xFF2563EB),
                bgColor: const Color(0xFFEFF6FF),
                onTap: onUsersTap,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEEEEEE), width: 1.1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x05000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textMain,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
