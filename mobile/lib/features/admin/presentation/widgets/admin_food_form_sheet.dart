import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../food/models/category_model.dart';
import '../../../food/models/food_model.dart';
import '../../cubit/admin_foods_cubit.dart';

class AdminFoodFormSheet {
  static void show(
    BuildContext context, {
    FoodModel? existingFood,
    required List<CategoryModel> categories,
  }) {
    final nameCtrl = TextEditingController(text: existingFood?.name ?? '');
    final priceCtrl = TextEditingController(
      text: existingFood != null ? existingFood.price.toInt().toString() : '',
    );
    final imageCtrl = TextEditingController(text: existingFood?.imageUrl ?? '');
    final timeCtrl = TextEditingController(
      text: existingFood?.deliveryTime ?? '15–20 phút',
    );
    final descCtrl = TextEditingController(
      text: existingFood?.description ?? '',
    );

    String? selectedCatId = existingFood?.categoryId.isNotEmpty == true
        ? existingFood!.categoryId
        : (categories.isNotEmpty ? categories.first.id : null);
    bool isAvailable = existingFood?.isAvailable ?? true;

    final cubit = context.read<AdminFoodsCubit>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existingFood == null ? 'Thêm món ăn mới' : 'Chỉnh sửa món ăn',
                  style: const TextStyle(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textMain,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Tên món ăn',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Giá bán (đ)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: timeCtrl,
                        decoration: InputDecoration(
                          labelText: 'Thời gian chuẩn bị',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (categories.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    value: categories.any((c) => c.id == selectedCatId)
                        ? selectedCatId
                        : categories.first.id,
                    decoration: InputDecoration(
                      labelText: 'Danh mục',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    items: categories
                        .map(
                          (cat) => DropdownMenuItem(
                            value: cat.id,
                            child: Text('${cat.icon} ${cat.name}'),
                          ),
                        )
                        .toList(),
                    onChanged: (val) => setSheetState(() => selectedCatId = val),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: imageCtrl,
                  decoration: InputDecoration(
                    labelText: 'Link ảnh món ăn (URL)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Mô tả món ăn',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.primaryRust,
                  title: const Text(
                    'Đang mở bán (Còn món)',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  value: isAvailable,
                  onChanged: (v) => setSheetState(() => isAvailable = v),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryRust,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    onPressed: () async {
                      final name = nameCtrl.text.trim();
                      final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
                      if (name.isEmpty || price <= 0) return;

                      Navigator.pop(ctx);
                      final payload = {
                        'name': name,
                        'price': price,
                        'image': imageCtrl.text.trim(),
                        'deliveryTime': timeCtrl.text.trim(),
                        'description': descCtrl.text.trim(),
                        'isAvailable': isAvailable,
                        if (selectedCatId != null) 'category': selectedCatId,
                      };

                      final err = await cubit.saveFood(
                        foodId: existingFood?.id,
                        payload: payload,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              err ??
                                  (existingFood == null
                                      ? 'Đã thêm món mới thành công!'
                                      : 'Đã cập nhật món ăn!'),
                            ),
                            backgroundColor: err == null
                                ? const Color(0xFF16A34A)
                                : Colors.redAccent,
                          ),
                        );
                      }
                    },
                    child: Text(
                      existingFood == null ? 'Thêm món mới' : 'Lưu thay đổi',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
