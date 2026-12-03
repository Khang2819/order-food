import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../models/admin_stats_model.dart';

class AdminTopFoodsSection extends StatelessWidget {
  final List<TopSellingFoodModel> topFoods;

  const AdminTopFoodsSection({
    super.key,
    required this.topFoods,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Món bán chạy nhất',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textMain,
              ),
            ),
            Text(
              'Top 5',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryRust,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (topFoods.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFEEEEEE)),
            ),
            child: const Center(
              child: Text(
                'Chưa có dữ liệu món bán chạy',
                style: TextStyle(color: AppColors.textSub, fontSize: 13),
              ),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFEEEEEE), width: 1.1),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x06000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: List.generate(topFoods.length, (index) {
                final food = topFoods[index];
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          // Hạng #1, #2...
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: index == 0
                                  ? AppColors.primaryRust
                                  : const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                '#${index + 1}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: index == 0
                                      ? Colors.white
                                      : AppColors.textSub,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),

                          // Ảnh món
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              width: 44,
                              height: 44,
                              color: const Color(0xFFF3F4F6),
                              child: food.image.isNotEmpty
                                  ? Image.network(
                                      food.image,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Icon(
                                        Icons.fastfood_rounded,
                                        color: AppColors.textHint,
                                        size: 20,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.fastfood_rounded,
                                      color: AppColors.textHint,
                                      size: 20,
                                    ),
                            ),
                          ),
                          const SizedBox(width: 10),

                          // Tên & số phần đã bán
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  food.name,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textMain,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Đã bán ${food.totalSold} phần',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSub,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Doanh thu món
                          Text(
                            CurrencyFormatter.formatVnd(food.revenue),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryRust,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (index < topFoods.length - 1)
                      const Divider(
                        height: 1,
                        indent: 14,
                        endIndent: 14,
                        color: Color(0xFFEEEEEE),
                      ),
                  ],
                );
              }),
            ),
          ),
      ],
    );
  }
}
