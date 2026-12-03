import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../cubit/profile_cubit.dart';
import 'widgets/password_strength_card.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final currentPass = _currentCtrl.text.trim();
    final newPass = _newCtrl.text.trim();
    final confirmPass = _confirmCtrl.text.trim();

    if (currentPass.isEmpty || newPass.isEmpty || confirmPass.isEmpty) {
      _showSnack('Vui lòng điền đầy đủ tất cả các ô mật khẩu', isError: true);
      return;
    }
    if (newPass.length < 8) {
      _showSnack('Mật khẩu mới phải có ít nhất 8 ký tự', isError: true);
      return;
    }
    if (newPass == currentPass) {
      _showSnack('Mật khẩu mới cần khác mật khẩu hiện tại', isError: true);
      return;
    }
    if (newPass != confirmPass) {
      _showSnack('Xác nhận mật khẩu mới không khớp', isError: true);
      return;
    }

    setState(() => _isSubmitting = true);
    final errorMsg = await context.read<ProfileCubit>().changePassword(
          currentPassword: currentPass,
          newPassword: newPass,
        );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (errorMsg == null) {
      _showSnack('Đổi mật khẩu thành công!', isError: false);
      Navigator.pop(context);
    } else {
      _showSnack(errorMsg, isError: true);
    }
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            isError ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textMain),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Đổi mật khẩu',
          style: TextStyle(
            color: AppColors.textMain,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFEEEEEE)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Logo FoodHub Sài Gòn + Badge khóa nhỏ
            Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primaryRust,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.ramen_dining_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    Positioned(
                      bottom: -3,
                      right: -4,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFEEEEEE),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.lock_rounded,
                          size: 11,
                          color: AppColors.primaryRust,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FoodHub Sài Gòn',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryRust,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Bảo mật tài khoản',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSub,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 2. Tiêu đề "Tạo mật khẩu mới" & mô tả
            const Text(
              'Tạo mật khẩu mới',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppColors.textMain,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Để bảo vệ tài khoản FoodHub Sài Gòn và các phương thức thanh toán đã lưu, mật khẩu mới cần khác mật khẩu hiện tại.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSub,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),

            // 3. Mật khẩu hiện tại + Quên mật khẩu?
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Mật khẩu hiện tại',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMain,
                  ),
                ),
                GestureDetector(
                  onTap: () => _showSnack(
                    'Vui lòng liên hệ CSKH để đặt lại mật khẩu qua Email',
                    isError: false,
                  ),
                  child: const Text(
                    'Quên mật khẩu?',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryRust,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildPasswordInput(
              controller: _currentCtrl,
              hint: '••••••••••',
              prefixIcon: Icons.lock_outline_rounded,
              obscure: _obscureCurrent,
              onToggleObscure: () =>
                  setState(() => _obscureCurrent = !_obscureCurrent),
            ),
            const SizedBox(height: 18),

            // 4. Mật khẩu mới
            const Text(
              'Mật khẩu mới',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textMain,
              ),
            ),
            const SizedBox(height: 8),
            _buildPasswordInput(
              controller: _newCtrl,
              hint: 'Tối thiểu 8 ký tự',
              prefixIcon: Icons.key_outlined,
              obscure: _obscureNew,
              onChanged: (_) => setState(() {}),
              onToggleObscure: () => setState(() => _obscureNew = !_obscureNew),
            ),
            const SizedBox(height: 14),

            // 5. Khung đánh giá độ mạnh mật khẩu
            PasswordStrengthCard(password: _newCtrl.text),
            const SizedBox(height: 18),

            // 6. Xác nhận mật khẩu mới
            const Text(
              'Xác nhận mật khẩu mới',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textMain,
              ),
            ),
            const SizedBox(height: 8),
            _buildPasswordInput(
              controller: _confirmCtrl,
              hint: 'Nhập lại mật khẩu mới',
              prefixIcon: Icons.verified_user_outlined,
              obscure: _obscureConfirm,
              onToggleObscure: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
            ),
            const SizedBox(height: 24),

            // 7. Nút Cập nhật mật khẩu
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryRust,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _isSubmitting ? null : _handleSubmit,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.2,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle_outline_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Cập nhật mật khẩu',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordInput({
    required TextEditingController controller,
    required String hint,
    required IconData prefixIcon,
    required bool obscure,
    required VoidCallback onToggleObscure,
    ValueChanged<String>? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.1),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 14, color: AppColors.textMain),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 13.5, color: Color(0xFF9CA3AF)),
          prefixIcon: Icon(prefixIcon, color: AppColors.textSub, size: 20),
          suffixIcon: IconButton(
            icon: Icon(
              obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              color: AppColors.textSub,
              size: 20,
            ),
            onPressed: onToggleObscure,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}
