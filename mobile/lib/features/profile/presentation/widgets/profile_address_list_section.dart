import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../models/delivery_address_model.dart';

class ProfileAddressListSection extends StatelessWidget {
  final List<DeliveryAddressModel> addresses;
  final VoidCallback onAddNewTap;
  final ValueChanged<DeliveryAddressModel>? onEditAddress;

  const ProfileAddressListSection({
    super.key,
    required this.addresses,
    required this.onAddNewTap,
    this.onEditAddress,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Tiêu đề "Sổ địa chỉ giao hàng - 2 địa chỉ lưu"
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: const [
                Icon(
                  Icons.location_on_outlined,
                  size: 19,
                  color: AppColors.primaryRust,
                ),
                SizedBox(width: 6),
                Text(
                  'Sổ địa chỉ giao hàng',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textMain,
                  ),
                ),
              ],
            ),
            Text(
              '${addresses.length} địa chỉ lưu',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSub,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 2. Danh sách các thẻ địa chỉ
        ...addresses.map((addr) => _buildAddressItem(addr)),

        // 3. Nút "+ Thêm địa chỉ nhận món mới"
        GestureDetector(
          onTap: onAddNewTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primaryRust.withValues(alpha: 0.3),
                width: 1.1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(
                  Icons.add_location_alt_outlined,
                  size: 18,
                  color: AppColors.primaryRust,
                ),
                SizedBox(width: 8),
                Text(
                  '+ Thêm địa chỉ nhận món mới',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryRust,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddressItem(DeliveryAddressModel addr) {
    final bool isHome = addr.title == 'Nhà riêng';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Icon Nhà riêng / Công ty
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFECE5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isHome ? Icons.home_rounded : Icons.apartment_rounded,
                  size: 18,
                  color: AppColors.primaryRust,
                ),
              ),
              const SizedBox(width: 8),

              // Tên tiêu đề (Nhà riêng / Công ty)
              Text(
                addr.title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textMain,
                ),
              ),
              const SizedBox(width: 8),

              // Tag "Mặc định"
              if (addr.isDefault)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primaryRust,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Mặc định',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),

              const Spacer(),

              // Nút chỉnh sửa nhỏ bên phải
              GestureDetector(
                onTap: () => onEditAddress?.call(addr),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF3F4F6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.edit_note_rounded,
                    size: 18,
                    color: AppColors.textMain,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Địa chỉ chi tiết
          Text(
            addr.address,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSub,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),

          // Khung ghi chú (Lầu 4, bấm chuông / Gặp lễ tân tòa nhà A)
          if (addr.note.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isHome ? Icons.info_outline_rounded : Icons.badge_outlined,
                    size: 14,
                    color: AppColors.textHint,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    addr.note,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSub,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
