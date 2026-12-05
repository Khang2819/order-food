import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../models/order_model.dart';

class OrderCardItem extends StatelessWidget {
  final OrderModel order;
  final VoidCallback? onDetailTap;
  final VoidCallback? onReorderTap;
  final VoidCallback? onReviewTap;
  final VoidCallback? onFindSimilarTap;
  final VoidCallback? onHideTap;

  const OrderCardItem({
    super.key,
    required this.order,
    this.onDetailTap,
    this.onReorderTap,
    this.onReviewTap,
    this.onFindSimilarTap,
    this.onHideTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isCancelled = order.status == 'cancelled';

    return GestureDetector(
      onTap: onDetailTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Hàng thông tin Quán (Ảnh, Tên + Verified, Địa chỉ/Thời gian, Badge trạng thái)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ảnh món ăn / quán
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ColorFiltered(
                  colorFilter:
                      isCancelled
                          ? const ColorFilter.mode(
                            Colors.grey,
                            BlendMode.saturation,
                          )
                          : const ColorFilter.mode(
                            Colors.transparent,
                            BlendMode.multiply,
                          ),
                  child: Container(
                    width: 52,
                    height: 52,
                    color: const Color(0xFFF3F4F6),
                    child:
                        order.restaurantImage.isNotEmpty
                            ? Image.network(
                              order.restaurantImage,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (_, __, ___) => const Icon(
                                    Icons.restaurant_rounded,
                                    color: AppColors.textSub,
                                  ),
                            )
                            : const Icon(
                              Icons.restaurant_rounded,
                              color: AppColors.textSub,
                            ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Tên quán, Verified & Địa chỉ/Thời gian
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            order.restaurantName,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textMain,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (order.isRestaurantVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified_rounded,
                            size: 15,
                            color: AppColors.primaryRust,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${order.restaurantLocation} • ${order.formattedDate}',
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
              const SizedBox(width: 6),

              // Tag trạng thái + Nút xóa khỏi lịch sử (chỉ hiện với đơn đã xong/đã hủy)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildStatusBadge(),
                  if (onHideTap != null &&
                      (order.status == 'completed' ||
                          order.status == 'cancelled')) ...[
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: onHideTap,
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: AppColors.textHint,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 2. Nội dung giữa: Chi tiết món + Tiền HOẶC Khung lý do hủy
          if (isCancelled) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1F2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 15,
                    color: Color(0xFFDC2626),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF7F1D1D),
                        ),
                        children: [
                          const TextSpan(text: 'Lý do: '),
                          TextSpan(
                            text:
                                order.cancelReason.isNotEmpty
                                    ? order.cancelReason
                                    : 'Hết món đặc biệt',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tóm tắt món
                  Text(
                    order.itemsSummary,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMain,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),

                  // Phương thức thanh toán & Tổng tiền
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            order.paymentMethod == 'cash'
                                ? Icons.payments_outlined
                                : Icons.account_balance_wallet_outlined,
                            size: 14,
                            color: AppColors.textSub,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            order.paymentMethodLabel,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSub,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        CurrencyFormatter.formatVnd(order.totalAmount),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textMain,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),

          // 3. Hàng nút hành động dưới cùng
          _buildActionButtons(context, isCancelled),
        ],
      ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    Color bg;
    Color text;
    String label;

    switch (order.status.toLowerCase()) {
      case 'completed':
        bg = const Color(0xFFE8F8EE);
        text = const Color(0xFF16A34A);
        label = 'Đã giao';
        break;
      case 'cancelled':
        bg = const Color(0xFFFDE8E8);
        text = const Color(0xFFDC2626);
        label = 'Đã hủy đơn';
        break;
      case 'delivering':
        bg = const Color(0xFFFFECE5);
        text = AppColors.primaryRust;
        label = 'Đang giao';
        break;
      default:
        bg = const Color(0xFFF3F4F6);
        text = const Color(0xFF6B7280);
        label = order.statusLabel;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: text,
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, bool isCancelled) {
    if (isCancelled) {
      // Đơn bị hủy: Nút full width "Tìm quán tương tự"
      return GestureDetector(
        onTap: onFindSimilarTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.storefront_outlined,
                size: 16,
                color: Color(0xFF374151),
              ),
              SizedBox(width: 6),
              Text(
                'Tìm quán tương tự',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF374151),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Đơn thành công: 3 nút (Xem chi tiết | ⭐ Đánh giá | Đặt lại)
    final bool canReview = order.status == 'completed' && onReviewTap != null;

    if (canReview) {
      return Row(
        children: [
          Expanded(
            flex: 3,
            child: GestureDetector(
              onTap: onDetailTap,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFE5E7EB),
                    width: 1.1,
                  ),
                ),
                child: const Center(
                  child: Text(
                    'Chi tiết',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: GestureDetector(
              onTap: onReviewTap,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFFDE68A),
                    width: 1.1,
                  ),
                ),
                child: const Center(
                  child: Text(
                    '⭐ Đánh giá',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFD97706),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 4,
            child: GestureDetector(
              onTap: onReorderTap,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: AppColors.primaryRust,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x208B3A1C),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.replay_rounded, size: 14, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      'ĐẶT LẠI',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        // Nút bên trái: "Xem chi tiết"
        Expanded(
          flex: 4,
          child: GestureDetector(
            onTap: onDetailTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFE5E7EB),
                  width: 1.1,
                ),
              ),
              child: const Center(
                child: Text(
                  'Xem chi tiết',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF374151),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),

        // Nút bên phải: ĐẶT LẠI ĐƠN
        Expanded(
          flex: 6,
          child: GestureDetector(
            onTap: onReorderTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.primaryRust,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x208B3A1C),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.replay_rounded, size: 15, color: Colors.white),
                  SizedBox(width: 4),
                  Text(
                    'ĐẶT LẠI ĐƠN NÀY',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
