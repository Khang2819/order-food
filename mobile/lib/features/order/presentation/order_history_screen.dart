import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../cubit/order_list_cubit.dart';
import '../cubit/order_list_state.dart';
import 'widgets/order_card_item.dart';
import 'widgets/order_footer_info.dart';
import 'widgets/order_header_and_search.dart';
import 'widgets/order_quick_reorder_banner.dart';
import 'widgets/order_tab_selector.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrderListCubit()..fetchOrders(),
      child: const _OrderHistoryView(),
    );
  }
}

class _OrderHistoryView extends StatelessWidget {
  const _OrderHistoryView();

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
                Icons.restaurant_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
        title: const Text(
          'Đơn Hàng',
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
      body: BlocBuilder<OrderListCubit, OrderListState>(
        builder: (context, state) {
          if (state is OrderListLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryRust),
            );
          }

          if (state is OrderListError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline_rounded, size: 48, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(state.message, style: const TextStyle(color: AppColors.textSub)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context.read<OrderListCubit>().fetchOrders(),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryRust),
                    child: const Text('Thử lại', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
          }

          if (state is OrderListLoaded) {
            final orders = state.displayedOrders;

            return RefreshIndicator(
              color: AppColors.primaryRust,
              onRefresh: () => context.read<OrderListCubit>().fetchOrders(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Tiêu đề "Đơn Hàng Của Bạn" & Ô tìm kiếm
                    OrderHeaderAndSearch(
                      onSearchChanged: (q) =>
                          context.read<OrderListCubit>().searchOrders(q),
                      onFilterTap: () {},
                    ),
                    const SizedBox(height: 14),

                    // 2. Chuyển Tab (Đang giao [1] | Lịch sử đơn cũ [12])
                    OrderTabSelector(
                      selectedIndex: state.selectedTabIndex,
                      deliveringCount: state.deliveringCount,
                      historyCount: state.historyCount,
                      onTabSelected: (index) =>
                          context.read<OrderListCubit>().switchTab(index),
                    ),
                    const SizedBox(height: 14),

                    // 3. Banner Đặt lại món ăn gần nhất chỉ với 1 chạm
                    OrderQuickReorderBanner(
                      onReorderTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Đang thêm lại món ăn vào giỏ hàng...'),
                            backgroundColor: AppColors.primaryRust,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 18),

                    // 4. Tiêu đề "Đơn gần đây - Tháng 11, 2026"
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'Đơn gần đây',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textMain,
                          ),
                        ),
                        Text(
                          'Tháng 11, 2026',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSub,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // 5. Danh sách các thẻ đơn hàng
                    if (orders.isEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Column(
                            children: const [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 54,
                                color: Color(0xFFD1D5DB),
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Không tìm thấy đơn hàng nào',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSub,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ] else ...[
                      ...orders.map(
                        (order) => OrderCardItem(
                          order: order,
                          onDetailTap: () {},
                          onReorderTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Đã thêm món từ ${order.restaurantName} vào giỏ hàng!'),
                                backgroundColor: AppColors.primaryRust,
                              ),
                            );
                          },
                          onReviewTap: () {},
                          onFindSimilarTap: () {},
                        ),
                      ),
                    ],

                    // 6. Footer thông báo xem hết đơn
                    OrderFooterInfo(
                      count: state.historyCount > 0 ? state.historyCount : 12,
                    ),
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
