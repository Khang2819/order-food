import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../order/models/order_model.dart';

class AdminOrderManageCard extends StatelessWidget {
  final OrderModel order;
  final bool isUpdating;
  final ValueChanged<String> onUpdateStatus;
  final VoidCallback onCancelOrder;

  const AdminOrderManageCard({
    super.key,
    required this.order,
    required this.isUpdating,
    required this.onUpdateStatus,
    required this.onCancelOrder,
  });

  String get _relativeTime {
    final diff = DateTime.now().difference(order.createdAt);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    return '${diff.inDays} ngày trước';
  }

  @override
  Widget build(BuildContext context) {
    final shortId = order.id.length > 4
        ? order.id.substring(order.id.length - 4).toUpperCase()
        : order.id.toUpperCase();
    final isPending = order.status == 'pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isPending
              ? const Color(0xFFFFD5C6)
              : const Color(0xFFEEEEEE),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x07000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Viền cam nổi bật trên cùng đối với đơn đang chờ nhận
            if (isPending)
              Container(height: 3.5, color: const Color(0xFFD9480F)),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Mã đơn #FD-XXXX + Thời gian + Badge trạng thái
                  Row(
                    children: [
                      Text(
                        '#FD-$shortId',
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textMain,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3.5,
                        ),
                        decoration: BoxDecoration(
                          color: isPending
                              ? const Color(0xFFFEF3C7)
                              : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 12,
                              color: isPending
                                  ? const Color(0xFFB45309)
                                  : AppColors.textSub,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _relativeTime,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isPending
                                    ? const Color(0xFFB45309)
                                    : AppColors.textSub,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      _buildStatusBadge(),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 2. Khung thông tin khách hàng
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: Color(0xFFECEEF1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person_outline_rounded,
                            size: 17,
                            color: AppColors.textSub,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.customerName,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textMain,
                                ),
                              ),
                              if (order.customerPhone.isNotEmpty)
                                Text(
                                  order.customerPhone,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSub,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (order.customerPhone.isNotEmpty)
                          const Icon(
                            Icons.phone_outlined,
                            size: 18,
                            color: AppColors.primaryRust,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 3. Danh sách từng món kèm size/topping & giá
                  ...order.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 26,
                            child: Text(
                              '${item.quantity}x',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textMain,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textMain,
                                  ),
                                ),
                                if (item.sizeName.isNotEmpty)
                                  Text(
                                    item.sizeName,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textSub,
                                    ),
                                  ),
                                if (item.toppings.isNotEmpty)
                                  Text(
                                    '+ Topping: ${item.toppings.join(', ')}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textSub,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            CurrencyFormatter.formatVnd(
                              item.price * item.quantity,
                            ),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMain,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 4. Ghi chú giao hàng / bếp (nếu có)
                  if (order.deliveryAddress.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '!  ',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFD97706),
                            ),
                          ),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF78350F),
                                  height: 1.35,
                                ),
                                children: [
                                  const TextSpan(
                                    text: 'Địa chỉ giao: ',
                                    style: TextStyle(fontWeight: FontWeight.w800),
                                  ),
                                  TextSpan(text: order.deliveryAddress),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),

                  // 5. Trạng thái thanh toán & Tổng tiền
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: order.paymentMethod == 'cash'
                                  ? const Color(0xFFD97706)
                                  : order.isPaid
                                      ? const Color(0xFF16A34A)
                                      : const Color(0xFFDC2626),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            order.paymentMethod == 'cash'
                                ? 'Tiền mặt (COD)'
                                : order.isPaid
                                    ? 'Đã thanh toán ${order.paymentMethodLabel}'
                                    : 'Chưa thanh toán (${order.paymentMethodLabel})',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: order.paymentMethod == 'cash'
                                  ? const Color(0xFFB45309)
                                  : order.isPaid
                                      ? const Color(0xFF15803D)
                                      : const Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        CurrencyFormatter.formatVnd(order.totalAmount),
                        style: TextStyle(
                          fontSize: 17.5,
                          fontWeight: FontWeight.w900,
                          color: isPending
                              ? AppColors.primaryRust
                              : AppColors.textMain,
                        ),
                      ),
                    ],
                  ),

                  // 6. Hàng nút hành động (Từ chối / Tiếp nhận & Nấu)
                  if (order.status != 'completed' &&
                      order.status != 'cancelled') ...[
                    const SizedBox(height: 14),
                    _buildActionRow(isPending),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    Color bg;
    Color text;
    switch (order.status) {
      case 'pending':
        bg = const Color(0xFFFFECE5);
        text = AppColors.primaryRust;
        break;
      case 'preparing':
        bg = const Color(0xFFFEF3C7);
        text = const Color(0xFFD97706);
        break;
      case 'delivering':
        bg = const Color(0xFFEFF6FF);
        text = const Color(0xFF2563EB);
        break;
      case 'completed':
        bg = const Color(0xFFE8F8EE);
        text = const Color(0xFF16A34A);
        break;
      case 'cancelled':
      default:
        bg = const Color(0xFFFFF1F2);
        text = const Color(0xFFDC2626);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        order.statusLabel,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: text,
        ),
      ),
    );
  }

  Widget _buildActionRow(bool isPending) {
    if (isUpdating) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              color: AppColors.primaryRust,
              strokeWidth: 2.2,
            ),
          ),
        ),
      );
    }

    final bool awaitingOnlinePayment =
        order.paymentMethod != 'cash' && !order.isPaid;

    if (isPending) {
      return Row(
        children: [
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 46,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFF3F4F6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: onCancelOrder,
                child: const Text(
                  'Từ chối đơn',
                  style: TextStyle(
                    color: AppColors.textMain,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 6,
            child: SizedBox(
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      awaitingOnlinePayment
                          ? const Color(0xFFD1D5DB)
                          : const Color(0xFFC2410C),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed:
                    awaitingOnlinePayment
                        ? null
                        : () => onUpdateStatus('preparing'),
                child: Text(
                  awaitingOnlinePayment
                      ? 'Chờ khách thanh toán'
                      : 'Tiếp nhận & Nấu',
                  style: TextStyle(
                    color:
                        awaitingOnlinePayment
                            ? const Color(0xFF6B7280)
                            : Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    final nextLabel =
        order.status == 'preparing' ? 'Giao cho tài xế' : 'Hoàn tất đơn hàng';
    final nextStatus =
        order.status == 'preparing' ? 'delivering' : 'completed';
    final nextColor = order.status == 'preparing'
        ? AppColors.primaryRust
        : const Color(0xFF16A34A);

    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: nextColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () => onUpdateStatus(nextStatus),
        child: Text(
          nextLabel,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 13.5,
          ),
        ),
      ),
    );
  }
}
