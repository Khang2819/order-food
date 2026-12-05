import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../order/models/order_model.dart';
import '../../cubit/order_review_cubit.dart';
import '../../cubit/order_review_state.dart';
import '../../models/review_model.dart';

class OrderReviewBottomSheet extends StatefulWidget {
  final OrderModel order;

  const OrderReviewBottomSheet({super.key, required this.order});

  static Future<void> show(BuildContext context, OrderModel order) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider(
        create: (_) => OrderReviewCubit()..loadOrderReviews(order.id),
        child: OrderReviewBottomSheet(order: order),
      ),
    );
  }

  @override
  State<OrderReviewBottomSheet> createState() => _OrderReviewBottomSheetState();
}

class _OrderReviewBottomSheetState extends State<OrderReviewBottomSheet> {
  int _selectedIndex = 0;

  List<OrderItemModel> get _uniqueItems {
    final seenFoodIds = <String>{};
    return widget.order.items.where((item) {
      if (item.foodId.isEmpty || seenFoodIds.contains(item.foodId)) {
        return false;
      }
      seenFoodIds.add(item.foodId);
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final uniqueItems = _uniqueItems;
    final safeIndex =
        uniqueItems.isEmpty ? 0 : _selectedIndex.clamp(0, uniqueItems.length - 1);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFD1D5DB),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 12, 10),
            child: Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: Color(0xFFF59E0B),
                  size: 24,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Đánh giá món ăn',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textMain,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppColors.textSub),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          Flexible(
            child: BlocConsumer<OrderReviewCubit, OrderReviewState>(
              listener: (context, state) {
                if (state is OrderReviewSubmitSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: const Color(0xFF16A34A),
                    ),
                  );
                } else if (state is OrderReviewError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: const Color(0xFFDC2626),
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is OrderReviewLoading || state is OrderReviewInitial) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryRust,
                      ),
                    ),
                  );
                }

                if (uniqueItems.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Không có món ăn nào để đánh giá trong đơn này.',
                      style: TextStyle(color: AppColors.textSub),
                    ),
                  );
                }

                final Map<String, ReviewModel> reviewedMap =
                    state is OrderReviewReady
                        ? state.reviewedByFoodId
                        : state is OrderReviewSubmitSuccess
                            ? state.reviewedByFoodId
                            : {};
                final bool isSubmitting =
                    state is OrderReviewReady && state.isSubmitting;

                final currentItem = uniqueItems[safeIndex];
                final existingReview = reviewedMap[currentItem.foodId];

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (uniqueItems.length > 1) ...[
                        const Text(
                          'Chọn món trong đơn để đánh giá:',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSub,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 44,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: uniqueItems.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final item = uniqueItems[index];
                              final isSelected = index == safeIndex;
                              final isRated =
                                  reviewedMap.containsKey(item.foodId);

                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedIndex = index),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        isSelected
                                            ? AppColors.primaryRust
                                            : Colors.white,
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(
                                      color:
                                          isSelected
                                              ? AppColors.primaryRust
                                              : const Color(0xFFE5E7EB),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (isRated) ...[
                                        Icon(
                                          Icons.check_circle_rounded,
                                          size: 15,
                                          color:
                                              isSelected
                                                  ? Colors.white
                                                  : const Color(0xFF16A34A),
                                        ),
                                        const SizedBox(width: 5),
                                      ],
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 160,
                                        ),
                                        child: Text(
                                          item.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color:
                                                isSelected
                                                    ? Colors.white
                                                    : AppColors.textMain,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      _OrderItemReviewCard(
                        key: ValueKey(currentItem.foodId),
                        orderId: widget.order.id,
                        item: currentItem,
                        existingReview: existingReview,
                        isSubmitting: isSubmitting,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderItemReviewCard extends StatefulWidget {
  final String orderId;
  final OrderItemModel item;
  final ReviewModel? existingReview;
  final bool isSubmitting;

  const _OrderItemReviewCard({
    super.key,
    required this.orderId,
    required this.item,
    required this.existingReview,
    required this.isSubmitting,
  });

  @override
  State<_OrderItemReviewCard> createState() => _OrderItemReviewCardState();
}

class _OrderItemReviewCardState extends State<_OrderItemReviewCard> {
  int _selectedRating = 5;
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existingReview;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEEEEEE)),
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
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 46,
                  height: 46,
                  color: const Color(0xFFFFECE5),
                  child:
                      widget.item.image.startsWith('http')
                          ? Image.network(
                            widget.item.image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.fastfood_rounded,
                              color: AppColors.primaryRust,
                            ),
                          )
                          : const Icon(
                            Icons.fastfood_rounded,
                            color: AppColors.primaryRust,
                          ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.name,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textMain,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.item.sizeName.isNotEmpty)
                      Text(
                        'Size: ${widget.item.sizeName} • SL: ${widget.item.quantity}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSub,
                        ),
                      ),
                  ],
                ),
              ),
              if (existing != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F8EE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Đã đánh giá ${existing.rating}★',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (existing != null) ...[
            Row(
              children: List.generate(
                5,
                (i) => Icon(
                  i < existing.rating
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  size: 18,
                  color: const Color(0xFFF59E0B),
                ),
              ),
            ),
            if (existing.comment.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                existing.comment,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSub,
                  height: 1.4,
                ),
              ),
            ],
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final star = index + 1;
                return IconButton(
                  onPressed: widget.isSubmitting
                      ? null
                      : () => setState(() => _selectedRating = star),
                  icon: Icon(
                    star <= _selectedRating
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    size: 32,
                    color: const Color(0xFFF59E0B),
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _commentController,
              maxLines: 3,
              maxLength: 500,
              enabled: !widget.isSubmitting,
              style: const TextStyle(fontSize: 13, color: AppColors.textMain),
              decoration: InputDecoration(
                hintText: 'Chia sẻ cảm nhận của bạn về món ăn...',
                hintStyle: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textHint,
                ),
                filled: true,
                fillColor: const Color(0xFFFCFCFD),
                counterText: '',
                contentPadding: const EdgeInsets.all(12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.primaryRust),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryRust,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  elevation: 0,
                ),
                onPressed: widget.isSubmitting
                    ? null
                    : () {
                        context.read<OrderReviewCubit>().submitReview(
                              orderId: widget.orderId,
                              foodId: widget.item.foodId,
                              rating: _selectedRating,
                              comment: _commentController.text,
                            );
                      },
                child: widget.isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Gửi đánh giá',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
