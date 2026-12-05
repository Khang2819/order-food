import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/socket_service.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../order/models/order_model.dart';
import 'admin_dashboard_screen.dart';
import 'admin_foods_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_vouchers_screen.dart';

class AdminShellScreen extends StatefulWidget {
  final int initialIndex;

  const AdminShellScreen({super.key, this.initialIndex = 0});

  @override
  State<AdminShellScreen> createState() => AdminShellScreenState();

  static AdminShellScreenState? of(BuildContext context) {
    return context.findAncestorStateOfType<AdminShellScreenState>();
  }
}

class AdminShellScreenState extends State<AdminShellScreen> {
  late int _currentIndex;
  int _unreadNewOrders = 0;
  StreamSubscription<Map<String, dynamic>>? _newOrderSub;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    SocketService.instance.connect();
    _newOrderSub = SocketService.instance.onNewOrder.listen((data) {
      if (!mounted) return;
      final incoming = OrderModel.fromJson(data);
      if (_currentIndex != 1) {
        setState(() => _unreadNewOrders++);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryRust,
          content: Text(
            '🔔 Đơn mới từ ${incoming.customerName} (${CurrencyFormatter.formatVnd(incoming.totalAmount)})',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          action: SnackBarAction(
            label: 'Xem ngay',
            textColor: Colors.white,
            onPressed: () => switchTab(1),
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _newOrderSub?.cancel();
    super.dispose();
  }

  void switchTab(int index) {
    setState(() {
      _currentIndex = index;
      if (index == 1) {
        _unreadNewOrders = 0;
      }
    });
  }

  final List<Widget> _screens = const [
    AdminDashboardScreen(),
    AdminOrdersScreen(),
    AdminFoodsScreen(),
    AdminVouchersScreen(),
  ];

  Widget _buildOrdersIcon(bool active) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(active ? Icons.receipt_long_rounded : Icons.receipt_long_outlined),
        if (_unreadNewOrders > 0)
          Positioned(
            right: -7,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
              decoration: BoxDecoration(
                color: const Color(0xFFDC2626),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                _unreadNewOrders > 9 ? '9+' : '$_unreadNewOrders',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: switchTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primaryRust,
          unselectedItemColor: AppColors.textSub,
          selectedFontSize: 11.5,
          unselectedFontSize: 11,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w800),
          elevation: 0,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard_rounded),
              label: 'Tổng quan',
            ),
            BottomNavigationBarItem(
              icon: _buildOrdersIcon(false),
              activeIcon: _buildOrdersIcon(true),
              label: 'Đơn hàng',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.restaurant_menu_outlined),
              activeIcon: Icon(Icons.restaurant_menu_rounded),
              label: 'Thực đơn',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.confirmation_number_outlined),
              activeIcon: Icon(Icons.confirmation_number_rounded),
              label: 'Voucher',
            ),
          ],
        ),
      ),
    );
  }
}
