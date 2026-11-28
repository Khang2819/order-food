import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../models/food_model.dart';

/// 1. Header cho từng mục (Chọn kích cỡ / Topping thêm yêu thích)
class FoodOptionSectionHeader extends StatelessWidget {
  final String title;
  final String badgeText;
  final bool isBadgeRequired;

  const FoodOptionSectionHeader({
    super.key,
    required this.title,
    required this.badgeText,
    required this.isBadgeRequired,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                color: AppColors.primaryRust,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textMain,
              ),
            ),
          ],
        ),
        if (isBadgeRequired)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFFFECE5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              badgeText,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryRust,
              ),
            ),
          )
        else
          Text(
            badgeText,
            style: const TextStyle(fontSize: 12, color: AppColors.textHint),
          ),
      ],
    );
  }
}

class FoodSizeOptionTile extends StatelessWidget {
  final FoodOption size;
  final bool isSelected;
  final VoidCallback onTap;

  const FoodSizeOptionTile({
    super.key,
    required this.size,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primaryRust : AppColors.border,
            width: isSelected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: isSelected ? AppColors.primaryRust : AppColors.textHint,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    size.name,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMain,
                    ),
                  ),
                  if (size.description.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      size.description,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSub,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Text(
              size.price > 0
                  ? '+${CurrencyFormatter.formatVnd(size.price)}'
                  : '+0đ',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isSelected ? AppColors.primaryRust : AppColors.textMain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 3. Dòng chọn Topping (Checkbox)
class FoodToppingOptionTile extends StatelessWidget {
  final FoodOption topping;
  final bool isChecked;
  final VoidCallback onTap;

  const FoodToppingOptionTile({
    super.key,
    required this.topping,
    required this.isChecked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isChecked ? AppColors.primaryRust : AppColors.border,
            width: isChecked ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: isChecked ? AppColors.primaryRust : Colors.white,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: isChecked ? AppColors.primaryRust : AppColors.textHint,
                  width: 1.5,
                ),
              ),
              child:
                  isChecked
                      ? const Icon(
                        Icons.check_rounded,
                        size: 15,
                        color: Colors.white,
                      )
                      : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    topping.name,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMain,
                    ),
                  ),
                  if (topping.description.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      topping.description,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSub,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Text(
              '+${CurrencyFormatter.formatVnd(topping.price)}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isChecked ? AppColors.primaryRust : AppColors.textMain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 4. Các badge thông số (Sao, Thời gian, Calories) và Thẻ bí quyết
class FoodMetaPillsAndSecretCard extends StatelessWidget {
  final FoodModel food;

  const FoodMetaPillsAndSecretCard({super.key, required this.food});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildPillItem(
              icon: Icons.star_rounded,
              iconColor: const Color(0xFFEA580C),
              label: '${food.rating} (${food.ratingCount})',
            ),
            const SizedBox(width: 10),
            _buildPillItem(
              icon: Icons.access_time_rounded,
              iconColor: AppColors.textSub,
              label: food.deliveryTime,
            ),
            const SizedBox(width: 10),
            _buildPillItem(
              icon: Icons.local_fire_department_rounded,
              iconColor: const Color(0xFFEA580C),
              label: food.calories,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7F2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFFE8DC), width: 1.2),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.restaurant_menu_rounded,
                    size: 18,
                    color: AppColors.primaryRust,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Bí quyết gia truyền',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textMain,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      food.secretTip,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSub,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPillItem({
    required IconData icon,
    required Color iconColor,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textMain,
            ),
          ),
        ],
      ),
    );
  }
}

/// 5. Thanh cố định dưới cùng (Tăng/giảm số lượng + Thêm vào giỏ)
class FoodDetailBottomBar extends StatelessWidget {
  final int quantity;
  final double totalPrice;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onAddToCart;

  const FoodDetailBottomBar({
    super.key,
    required this.quantity,
    required this.totalPrice,
    required this.onDecrement,
    required this.onIncrement,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  _buildQuantityBtn(
                    icon: Icons.remove_rounded,
                    onTap: onDecrement,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '$quantity',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textMain,
                      ),
                    ),
                  ),
                  _buildQuantityBtn(
                    icon: Icons.add_rounded,
                    isAdd: true,
                    onTap: onIncrement,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryRust,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  onPressed: onAddToCart,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.shopping_bag_outlined,
                        color: Colors.white,
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Thêm vào giỏ ${CurrencyFormatter.formatVnd(totalPrice)}',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityBtn({
    required IconData icon,
    bool isAdd = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isAdd ? AppColors.primaryRust : Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 18,
          color: isAdd ? Colors.white : AppColors.textMain,
        ),
      ),
    );
  }
}
