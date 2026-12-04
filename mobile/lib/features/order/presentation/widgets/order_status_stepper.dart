import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class OrderStatusStepper extends StatelessWidget {
  final String status;
  final String cancelReason;

  const OrderStatusStepper({
    super.key,
    required this.status,
    this.cancelReason = '',
  });

  int get _currentStep {
    switch (status.toLowerCase()) {
      case 'pending':
        return 0;
      case 'preparing':
        return 1;
      case 'delivering':
        return 2;
      case 'completed':
        return 3;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (status.toLowerCase() == 'cancelled') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F2),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFFECACA)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cancel_rounded,
              color: Color(0xFFDC2626),
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Đơn hàng đã bị hủy',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                  if (cancelReason.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      'Lý do: $cancelReason',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF7F1D1D),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    const steps = [
      ('Chờ nhận', Icons.receipt_long_rounded),
      ('Chuẩn bị', Icons.soup_kitchen_rounded),
      ('Đang giao', Icons.delivery_dining_rounded),
      ('Hoàn tất', Icons.check_circle_rounded),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Row(
        children: List.generate(steps.length, (index) {
          final isDone = index <= _currentStep;
          final (label, icon) = steps[index];
          return Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    if (index > 0)
                      Expanded(
                        child: Container(
                          height: 2.5,
                          color:
                              isDone
                                  ? AppColors.primaryRust
                                  : const Color(0xFFE5E7EB),
                        ),
                      ),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color:
                            isDone
                                ? AppColors.primaryRust
                                : const Color(0xFFF3F4F6),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 17,
                        color: isDone ? Colors.white : AppColors.textHint,
                      ),
                    ),
                    if (index < steps.length - 1)
                      Expanded(
                        child: Container(
                          height: 2.5,
                          color:
                              index < _currentStep
                                  ? AppColors.primaryRust
                                  : const Color(0xFFE5E7EB),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isDone ? FontWeight.w800 : FontWeight.w500,
                    color: isDone ? AppColors.primaryRust : AppColors.textSub,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
