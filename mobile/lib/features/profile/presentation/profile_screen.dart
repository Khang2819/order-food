import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_brand_logo.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/presentation/login_screen.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import 'widgets/profile_address_list_section.dart';
import 'widgets/profile_dialogs.dart';
import 'widgets/profile_header_card.dart';
import 'widgets/profile_payment_methods_section.dart';
import 'widgets/profile_settings_and_utilities_section.dart';
import 'change_password_screen.dart';
import 'favorite_foods_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isPickingImage = false;

  Future<void> _pickAndUploadAvatar(BuildContext context) async {
    if (_isPickingImage) return;
    _isPickingImage = true;

    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (pickedFile == null || !context.mounted) return;

      final cubit = context.read<ProfileCubit>();
      final ok = await cubit.updateProfile(
        avatarPath: pickedFile.path,
      );
      if (context.mounted) {
        final err = cubit.state.errorMessage;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? 'Cập nhật ảnh đại diện thành công!'
                  : (err ?? 'Tải ảnh thất bại, vui lòng thử lại'),
            ),
            backgroundColor: ok ? const Color(0xFF16A34A) : Colors.redAccent,
          ),
        );
      }
    } on PlatformException {
      // Bỏ qua nếu bộ chọn ảnh đang mở sẵn
    } finally {
      _isPickingImage = false;
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: const Text(
              'Đăng xuất tài khoản',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: const Text(
              'Bạn có chắc chắn muốn đăng xuất khỏi ứng dụng không?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  'Hủy',
                  style: TextStyle(color: AppColors.textSub),
                ),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await context.read<AuthCubit>().logout();
                  if (context.mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  }
                },
                child: const Text(
                  'Đăng xuất',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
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
        leadingWidth: 54,
        leading: const Padding(
          padding: EdgeInsets.only(left: 16, top: 10, bottom: 10),
          child: AppBrandLogo(),
        ),
        title: const Text(
          'Tài Khoản',
          style: TextStyle(
            color: AppColors.textMain,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.textMain,
              size: 24,
            ),
            onPressed: () {},
          ),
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
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          return RefreshIndicator(
            color: AppColors.primaryRust,
            onRefresh: () => context.read<ProfileCubit>().loadProfile(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                children: [
                  if (state.isUpdating)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: LinearProgressIndicator(
                        color: AppColors.primaryRust,
                      ),
                    ),

                  // 1. Thẻ thông tin cá nhân
                  ProfileHeaderCard(
                    name: state.name,
                    phone: state.phone,
                    email: state.email,
                    avatarUrl: state.avatar,
                    onAvatarTap: () => _pickAndUploadAvatar(context),
                    onEditTap:
                        () => ProfileDialogs.showEditProfileSheet(
                          context,
                          currentName: state.name,
                          currentPhone: state.phone,
                        ),
                  ),
                  const SizedBox(height: 18),

                  // 2. Sổ địa chỉ giao hàng
                  ProfileAddressListSection(
                    addresses: state.addresses,
                    onAddNewTap:
                        () => ProfileDialogs.showAddAddressSheet(context),
                    onEditAddress: (addr) {},
                  ),
                  const SizedBox(height: 18),

                  // 3. Phương thức thanh toán (MoMo, VietQR)
                  ProfilePaymentMethodsSection(
                    onManageTap: () {},
                    onMomoTap: () {},
                    onCardTap: () {},
                  ),
                  const SizedBox(height: 18),

                  // 4. Cài đặt & Tiện ích
                  ProfileSettingsAndUtilitiesSection(
                    onFavoritesTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FavoriteFoodsScreen(),
                        ),
                      );
                    },
                    onSecurityTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ChangePasswordScreen(),
                        ),
                      );
                    },
                    onNotificationTap: () {},
                    onSupportTap: () {},
                  ),
                  const SizedBox(height: 24),

                  // 5. Nút Đăng xuất tài khoản
                  GestureDetector(
                    onTap: () => _showLogoutDialog(context),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFECEB),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: const Color(0xFFFFD5D2),
                          width: 1,
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.logout_rounded,
                            color: Color(0xFFDC2626),
                            size: 19,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Đăng xuất tài khoản',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 6. Footer thương hiệu & Version
                  const Text(
                    'Bếp Việt • Hương Vị Nguyên Bản',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSub,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'v3.2.0 • Build 2026',
                    style: TextStyle(fontSize: 11, color: AppColors.textHint),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
