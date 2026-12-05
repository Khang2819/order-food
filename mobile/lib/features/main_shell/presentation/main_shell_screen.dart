import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/socket_service.dart';
import '../../cart/presentation/cart_screen.dart';
import '../../food/presentation/home_screen.dart';
import '../../order/models/order_model.dart';
import '../../order/presentation/order_history_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import 'widgets/main_bottom_nav_bar.dart';

class MainShellScreen extends StatefulWidget {
  final int initialIndex;

  const MainShellScreen({super.key, this.initialIndex = 0});

  @override
  State<MainShellScreen> createState() => MainShellScreenState();

  // Helper để các màn hình con có thể chuyển tab dễ dàng
  static MainShellScreenState? of(BuildContext context) {
    return context.findAncestorStateOfType<MainShellScreenState>();
  }
}

class MainShellScreenState extends State<MainShellScreen> {
  late int _currentIndex;
  int _unreadOrderCount = 0;
  StreamSubscription<Map<String, dynamic>>? _orderUpdatedSub;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    SocketService.instance.connect();
    _orderUpdatedSub = SocketService.instance.onOrderUpdated.listen((data) {
      if (!mounted) return;
      final updated = OrderModel.fromJson(data);
      if (_currentIndex != 1) {
        setState(() => _unreadOrderCount++);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryRust,
          content: Text(
            '📦 Đơn hàng cập nhật: ${updated.statusLabel}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          action: SnackBarAction(
            label: 'Xem',
            textColor: Colors.white,
            onPressed: () => switchTab(1),
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _orderUpdatedSub?.cancel();
    super.dispose();
  }

  void switchTab(int index) {
    setState(() {
      _currentIndex = index;
      if (index == 1) {
        _unreadOrderCount = 0;
      }
    });
  }

  // 4 Tab chính theo kiến trúc: Khám phá, Đơn hàng, Giỏ hàng, Tài khoản
  final List<Widget> _screens = const [
    HomeScreen(),
    OrderHistoryScreen(),
    CartScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: MainBottomNavBar(
        currentIndex: _currentIndex,
        orderBadgeCount: _unreadOrderCount,
        onTap: switchTab,
      ),
    );
  }
}
