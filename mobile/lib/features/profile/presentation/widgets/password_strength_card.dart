import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class PasswordStrengthCard extends StatelessWidget {
  final String password;

  const PasswordStrengthCard({
    super.key,
    required this.password,
  });

  bool get _hasMinLength => password.length >= 8;
  bool get _hasUpperAndLower =>
      RegExp(r'[A-Z]').hasMatch(password) && RegExp(r'[a-z]').hasMatch(password);
  bool get _hasDigitOrSpecial =>
      RegExp(r'[0-9!@#$%^&*(),.?":{}|<>_\-]').hasMatch(password);

  int get _passedCount {
    int count = 0;
    if (_hasMinLength) count++;
    if (_hasUpperAndLower) count++;
    if (_hasDigitOrSpecial) count++;
    return count;
  }

  String get _strengthLabel {
    if (password.isEmpty) return 'Chưa nhập';
    if (_passedCount <= 1) return 'Yếu';
    if (_passedCount == 2) return 'Trung bình';
    return 'Mạnh';
  }

  Color get _strengthColor {
    if (password.isEmpty) return AppColors.textSub;
    if (_passedCount <= 1) return const Color(0xFFDC2626);
    if (_passedCount == 2) return const Color(0xFFD97706);
    return const Color(0xFF16A34A);
  }

  int get _activeBars {
    if (password.isEmpty) return 0;
    if (_passedCount <= 1) return 1;
    if (_passedCount == 2) return 2;
    return 4;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Tiêu đề + trạng thái độ mạnh
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Độ mạnh mật khẩu',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSub,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                _strengthLabel,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: _strengthColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 2. Thanh 4 vạch đánh giá độ mạnh
          Row(
            children: List.generate(4, (index) {
              final isActive = index < _activeBars;
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(right: index < 3 ? 6 : 0),
                  decoration: BoxDecoration(
                    color: isActive ? _strengthColor : const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),

          // 3. Danh sách 3 tiêu chí
          _buildRuleItem(
            passed: _hasMinLength,
            text: 'Ít nhất 8 ký tự',
          ),
          const SizedBox(height: 8),
          _buildRuleItem(
            passed: _hasUpperAndLower,
            text: 'Bao gồm chữ hoa (A-Z) và chữ thường (a-z)',
          ),
          const SizedBox(height: 8),
          _buildRuleItem(
            passed: _hasDigitOrSpecial,
            text: 'Có ít nhất 1 chữ số hoặc ký tự đặc biệt',
          ),
        ],
      ),
    );
  }

  Widget _buildRuleItem({required bool passed, required String text}) {
    return Row(
      children: [
        Icon(
          passed ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 16,
          color: passed ? const Color(0xFF16A34A) : const Color(0xFF9CA3AF),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              color: passed ? AppColors.textMain : AppColors.textSub,
              fontWeight: passed ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
