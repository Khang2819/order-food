import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/storage/token_storage.dart';
import '../../auth/presentation/login_screen.dart';
import '../cubit/admin_dashboard_cubit.dart';
import '../cubit/admin_dashboard_state.dart';
import 'admin_shell_screen.dart';
import 'widgets/admin_quick_actions_section.dart';
import 'widgets/admin_revenue_banner.dart';
import 'widgets/admin_stat_card.dart';
import 'widgets/admin_top_foods_section.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminDashboardCubit()..loadDashboard(),
      child: const _AdminDashboardView(),
    );
  }
}

class _AdminDashboardView extends StatelessWidget {
  const _AdminDashboardView();

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Đăng xuất Admin',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text('Bạn có muốn thoát khỏi trang quản trị không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy', style: TextStyle(color: AppColors.textSub)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await TokenStorage.removeToken();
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
                color: Color(0xFFDC2626),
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
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 10, bottom: 10),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.primaryRust,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Icon(
                Icons.admin_panel_settings_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
        title: Row(
          children: [
            const Text(
              'Bếp Việt',
              style: TextStyle(
                color: AppColors.textMain,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'ADMIN',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryRust,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.textMain,
              size: 22,
            ),
            onPressed: () =>
                context.read<AdminDashboardCubit>().loadDashboard(),
          ),
          IconButton(
            icon: const Icon(
              Icons.logout_rounded,
              color: Color(0xFFDC2626),
              size: 22,
            ),
            onPressed: () => _showLogoutDialog(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocBuilder<AdminDashboardCubit, AdminDashboardState>(
        builder: (context, state) {
          if (state is AdminDashboardLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryRust),
            );
          }

          if (state is AdminDashboardError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message,
                      style: const TextStyle(color: AppColors.textSub)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryRust,
                    ),
                    onPressed: () =>
                        context.read<AdminDashboardCubit>().loadDashboard(),
                    child: const Text('Thử lại',
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
          }

          if (state is AdminDashboardLoaded) {
            final stats = state.stats;
            final inProgressOrders =
                stats.ordersByStatus.preparing + stats.ordersByStatus.delivering;

            return RefreshIndicator(
              color: AppColors.primaryRust,
              onRefresh: () =>
                  context.read<AdminDashboardCubit>().loadDashboard(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Tiêu đề
                    const Text(
                      'TỔNG QUAN HỆ THỐNG',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryRust,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Bảng Điều Khiển',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textMain,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 2. Banner Doanh thu hôm nay
                    AdminRevenueBanner(
                      todayRevenue: stats.todayRevenue,
                      totalRevenue: stats.totalRevenue,
                      todayOrders: stats.todayOrders,
                    ),
                    const SizedBox(height: 16),

                    // 3. Lưới 4 thẻ KPI
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.18,
                      children: [
                        AdminStatCard(
                          title: 'Đơn chờ duyệt',
                          value: '${stats.ordersByStatus.pending}',
                          subtitle: 'Cần xác nhận ngay',
                          icon: Icons.hourglass_top_rounded,
                          iconColor: const Color(0xFFD97706),
                          iconBgColor: const Color(0xFFFEF3C7),
                          onTap: () =>
                              AdminShellScreen.of(context)?.switchTab(1),
                        ),
                        AdminStatCard(
                          title: 'Đang chế biến & giao',
                          value: '$inProgressOrders',
                          subtitle:
                              'Hoàn tất: ${stats.ordersByStatus.completed} đơn',
                          icon: Icons.delivery_dining_rounded,
                          iconColor: AppColors.primaryRust,
                          iconBgColor: const Color(0xFFFFECE5),
                          onTap: () =>
                              AdminShellScreen.of(context)?.switchTab(1),
                        ),
                        AdminStatCard(
                          title: 'Món ăn thực đơn',
                          value: '${stats.totalFoods}',
                          subtitle: 'Đang mở bán',
                          icon: Icons.fastfood_rounded,
                          iconColor: const Color(0xFF16A34A),
                          iconBgColor: const Color(0xFFE8F8EE),
                          onTap: () =>
                              AdminShellScreen.of(context)?.switchTab(2),
                        ),
                        AdminStatCard(
                          title: 'Khách hàng',
                          value: '${stats.totalUsers}',
                          subtitle: 'Tài khoản đã đăng ký',
                          icon: Icons.group_rounded,
                          iconColor: const Color(0xFF2563EB),
                          iconBgColor: const Color(0xFFEFF6FF),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // 4. Lối tắt quản lý nhanh
                    AdminQuickActionsSection(
                      onOrdersTap: () =>
                          AdminShellScreen.of(context)?.switchTab(1),
                      onFoodsTap: () =>
                          AdminShellScreen.of(context)?.switchTab(2),
                      onVouchersTap: () =>
                          AdminShellScreen.of(context)?.switchTab(3),
                      onUsersTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Hiện có ${stats.totalUsers} khách hàng đang hoạt động',
                            ),
                            backgroundColor: AppColors.primaryRust,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // 5. Top món bán chạy
                    AdminTopFoodsSection(topFoods: stats.topFoods),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
