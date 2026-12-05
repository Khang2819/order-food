import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../cart/cubit/cart_cubit.dart';
import '../../profile/cubit/profile_cubit.dart';
import '../../review/cubit/food_review_cubit.dart';
import '../../review/presentation/widgets/food_reviews_section.dart';
import '../models/food_model.dart';
import 'widgets/food_option_selector.dart';

class FoodDetailScreen extends StatefulWidget {
  final FoodModel food;

  const FoodDetailScreen({super.key, required this.food});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  late FoodModel _food;
  int _quantity = 1;
  late String _selectedSizeId;
  final Set<String> _selectedToppingIds = {};
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _food = widget.food;
    _selectedSizeId = _food.sizes.isNotEmpty ? _food.sizes.first.id : '';
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  double get _totalPrice {
    double total = _food.price;

    final selectedSize = _food.sizes.firstWhere(
      (s) => s.id == _selectedSizeId,
      orElse: () => const FoodOption(id: '', name: '', price: 0),
    );
    total += selectedSize.price;

    for (final top in _food.toppings) {
      if (_selectedToppingIds.contains(top.id)) {
        total += top.price;
      }
    }

    return total * _quantity;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FoodReviewCubit()..fetchReviewsByFood(_food.id),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.textMain,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Chi Tiết Món Ăn',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textMain,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.primaryRust,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Ảnh món ăn lớn kèm các nút tương tác
                    _buildHeroImage(),
                    const SizedBox(height: 16),

                    // 2. Tên món ăn & Giá tiền
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            _food.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textMain,
                              height: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          CurrencyFormatter.formatVnd(_food.price),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primaryRust,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // 3. Mô tả món ăn
                    Text(
                      _food.description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSub,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 4. Thông số (Sao, Thời gian, Calories) & Bí quyết gia truyền
                    FoodMetaPillsAndSecretCard(food: _food),
                    const SizedBox(height: 22),

                    // 5. Mục "Chọn kích cỡ" (Radio)
                    if (_food.sizes.isNotEmpty) ...[
                      const FoodOptionSectionHeader(
                        title: 'Chọn kích cỡ',
                        badgeText: 'Bắt buộc',
                        isBadgeRequired: true,
                      ),
                      const SizedBox(height: 10),
                      ..._food.sizes.map(
                        (size) => FoodSizeOptionTile(
                          size: size,
                          isSelected: size.id == _selectedSizeId,
                          onTap:
                              () => setState(() => _selectedSizeId = size.id),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // 6. Mục "Topping thêm yêu thích" (Checkbox)
                    if (_food.toppings.isNotEmpty) ...[
                      const FoodOptionSectionHeader(
                        title: 'Topping thêm yêu thích',
                        badgeText: 'Tùy chọn',
                        isBadgeRequired: false,
                      ),
                      const SizedBox(height: 10),
                      ..._food.toppings.map(
                        (top) => FoodToppingOptionTile(
                          topping: top,
                          isChecked: _selectedToppingIds.contains(top.id),
                          onTap: () {
                            setState(() {
                              if (_selectedToppingIds.contains(top.id)) {
                                _selectedToppingIds.remove(top.id);
                              } else {
                                _selectedToppingIds.add(top.id);
                              }
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // 7. Mục "Ghi chú cho quán"
                    _buildNoteSection(),
                    const SizedBox(height: 22),

                    // 8. Đánh giá & Bình luận từ khách hàng
                    FoodReviewsSection(
                      averageRating: _food.rating,
                      ratingCount: _food.ratingCount,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // 8. Thanh cố định dưới cùng
            FoodDetailBottomBar(
              quantity: _quantity,
              totalPrice: _totalPrice,
              onDecrement: () {
                if (_quantity > 1) setState(() => _quantity--);
              },
              onIncrement: () => setState(() => _quantity++),
              onAddToCart: () {
                final selectedSize =
                    _food.sizes.isNotEmpty
                        ? _food.sizes.firstWhere(
                          (s) => s.id == _selectedSizeId,
                          orElse: () => _food.sizes.first,
                        )
                        : null;
                final selectedToppings =
                    _food.toppings
                        .where((t) => _selectedToppingIds.contains(t.id))
                        .toList();

                context.read<CartCubit>().addItem(
                  food: _food,
                  size: selectedSize,
                  toppings: selectedToppings,
                  quantity: _quantity,
                  note: _noteController.text.trim(),
                );

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Đã thêm $_quantity x ${_food.name.replaceAll('\n', ' ')} vào giỏ (${CurrencyFormatter.formatVnd(_totalPrice)})!',
                    ),
                    backgroundColor: AppColors.primaryRust,
                  ),
                );
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroImage() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: double.infinity,
            height: 240,
            color: AppColors.primaryLight,
            child:
                _food.imageUrl.startsWith('http')
                    ? Image.network(
                      _food.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildImagePlaceholder(),
                    )
                    : _buildImagePlaceholder(),
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: Builder(
            builder: (context) {
              final isFav = context
                  .watch<ProfileCubit>()
                  .state
                  .favoriteIds
                  .contains(_food.id);
              return _buildCircleIconButton(
                icon:
                    isFav
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                iconColor: isFav ? Colors.red : AppColors.textMain,
                onTap: () async {
                  final res = await context.read<ProfileCubit>().toggleFavorite(
                    _food.id,
                  );
                  if (!context.mounted) return;
                  if (res != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          res
                              ? 'Đã thêm vào danh sách yêu thích ❤️'
                              : 'Đã bỏ khỏi danh sách yêu thích',
                        ),
                        duration: const Duration(seconds: 1),
                        backgroundColor: AppColors.primaryRust,
                      ),
                    );
                  }
                },
              );
            },
          ),
        ),
        Positioned(
          bottom: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x20000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🔥', style: TextStyle(fontSize: 12)),
                const SizedBox(width: 4),
                Text(
                  _food.tag,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMain,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCircleIconButton({
    required IconData icon,
    Color iconColor = AppColors.textMain,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(235),
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: iconColor),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: AppColors.primaryLight,
      child: const Center(
        child: Icon(
          Icons.restaurant_rounded,
          size: 60,
          color: AppColors.primaryRust,
        ),
      ),
    );
  }

  Widget _buildNoteSection() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.edit_note_rounded,
                  size: 20,
                  color: AppColors.textMain,
                ),
                SizedBox(width: 6),
                Text(
                  'Ghi chú cho quán',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMain,
                  ),
                ),
              ],
            ),
            Text(
              '${_noteController.text.length}/120',
              style: const TextStyle(fontSize: 12, color: AppColors.textHint),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 1.2),
          ),
          child: TextField(
            controller: _noteController,
            maxLength: 120,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(fontSize: 13, color: AppColors.textMain),
            decoration: const InputDecoration(
              hintText: 'Ví dụ: Nhiều mỡ hành, nước mắm để riêng, ít cơm...',
              hintStyle: TextStyle(color: AppColors.textHint, fontSize: 12.5),
              border: InputBorder.none,
              counterText: '',
            ),
          ),
        ),
      ],
    );
  }
}
