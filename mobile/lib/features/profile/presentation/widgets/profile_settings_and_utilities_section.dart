import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class ProfileSettingsAndUtilitiesSection extends StatelessWidget {
  final VoidCallback? onFavoritesTap;
  final VoidCallback? onSecurityTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onSupportTap;

  const ProfileSettingsAndUtilitiesSection({
    super.key,
    this.onFavoritesTap,
    this.onSecurityTap,
    this.onNotificationTap,
    this.onSupportTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Tiêu đề "Cài đặt & Tiện ích"
        Row(
          children: const [
            Icon(Icons.tune_rounded, size: 19, color: AppColors.primaryRust),
            SizedBox(width: 6),
            Text(
              'Cài đặt & Tiện ích',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textMain,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 2. Khối Menu bo tròn
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border, width: 1.1),
            boxShadow: const [
              BoxShadow(
                color: Color(0x06000000),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              // Món ăn yêu thích
              _buildMenuItem(
                icon: Icons.favorite_border_rounded,
                title: 'Món ăn yêu thích',
                onTap: onFavoritesTap,
              ),
              const Divider(
                height: 1,
                indent: 56,
                endIndent: 16,
                color: AppColors.border,
              ),

              // Đổi mật khẩu & Bảo mật
              _buildMenuItem(
                icon: Icons.history_rounded,
                title: 'Đổi mật khẩu & Bảo mật',
                onTap: onSecurityTap,
              ),
              const Divider(
                height: 1,
                indent: 56,
                endIndent: 16,
                color: AppColors.border,
              ),

              // Cài đặt thông báo (Tag "Bật")
              _buildMenuItem(
                icon: Icons.notifications_none_rounded,
                title: 'Cài đặt thông báo',
                trailingText: 'Bật',
                onTap: onNotificationTap,
              ),
              const Divider(
                height: 1,
                indent: 56,
                endIndent: 16,
                color: AppColors.border,
              ),

              // Trung tâm trợ giúp & CSKH 24/7
              _buildMenuItem(
                icon: Icons.headset_mic_outlined,
                title: 'Trung tâm trợ giúp & CSKH 24/7',
                onTap: onSupportTap,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? trailingText,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            // Icon tròn xám
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: Color(0xFFF3F4F6),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: AppColors.textMain),
            ),
            const SizedBox(width: 12),

            // Tên mục
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMain,
                ),
              ),
            ),

            // Chữ phụ (ví dụ: "Bật")
            if (trailingText != null) ...[
              Text(
                trailingText,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryRust,
                ),
              ),
              const SizedBox(width: 4),
            ],

            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.textSub,
            ),
          ],
        ),
      ),
    );
  }
}
