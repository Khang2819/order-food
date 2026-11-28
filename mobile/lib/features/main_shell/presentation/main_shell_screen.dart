import 'package:flutter/material.dart';
import '../../cart/presentation/cart_screen.dart';
import '../../food/presentation/home_screen.dart';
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

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void switchTab(int index) {
    setState(() => _currentIndex = index);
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
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
      ),
    );
  }
}
