import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../cubit/admin_orders_cubit.dart';
import '../cubit/admin_orders_state.dart';
import 'widgets/admin_order_manage_card.dart';

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminOrdersCubit()..loadOrders(),
      child: const _AdminOrdersView(),
    );
  }
}

class _AdminOrdersView extends StatelessWidget {
  const _AdminOrdersView();

  static const _statusFilters = [
    ('all', 'Tất cả'),
    ('pending', 'Chờ nhận'),
    ('preparing', 'Chuẩn bị'),
    ('delivering', 'Đang giao'),
    ('completed', 'Hoàn tất'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Quản lý Đơn hàng',
          style: TextStyle(
            color: AppColors.textMain,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textMain),
            onPressed: () => context.read<AdminOrdersCubit>().loadOrders(),
          ),
        ],
      ),
      body: BlocBuilder<AdminOrdersCubit, AdminOrdersState>(
        builder: (context, state) {
          if (state is AdminOrdersLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryRust),
            );
          }

          if (state is AdminOrdersError) {
            return Center(
              child: Text(
                state.message,
                style: const TextStyle(color: AppColors.textSub),
              ),
            );
          }

          if (state is AdminOrdersLoaded) {
            final filtered = state.filteredOrders;

            return Column(
              children: [
                // Thanh lọc trạng thái đơn + Công tắc Tự động nhận đơn
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.only(top: 10, bottom: 10),
                  child: Column(
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: _statusFilters.map((entry) {
                            final (key, label) = entry;
                            final isSelected = state.selectedStatus == key;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(label),
                                selected: isSelected,
                                onSelected: (_) => context
                                    .read<AdminOrdersCubit>()
                                    .filterByStatus(key),
                                selectedColor: AppColors.primaryRust,
                                backgroundColor: const Color(0xFFF3F4F6),
                                showCheckmark: false,
                                labelStyle: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textSub,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide.none,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: state.autoAcceptOrders
                                ? const Color(0xFFE8F8EE)
                                : const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: state.autoAcceptOrders
                                  ? const Color(0xFFBBF7D0)
                                  : const Color(0xFFEEEEEE),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.bolt_rounded,
                                size: 18,
                                color: state.autoAcceptOrders
                                    ? const Color(0xFF16A34A)
                                    : AppColors.textSub,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  state.autoAcceptOrders
                                      ? 'Tự động nhận đơn: ĐANG BẬT'
                                      : 'Tự động nhận đơn hàng mới',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: state.autoAcceptOrders
                                        ? const Color(0xFF15803D)
                                        : AppColors.textMain,
                                  ),
                                ),
                              ),
                              Switch(
                                value: state.autoAcceptOrders,
                                activeColor: const Color(0xFF16A34A),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                onChanged: (val) => context
                                    .read<AdminOrdersCubit>()
                                    .toggleAutoAccept(val),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Danh sách đơn hàng
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.primaryRust,
                    onRefresh: () =>
                        context.read<AdminOrdersCubit>().loadOrders(),
                    child: filtered.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 80),
                              Center(
                                child: Text(
                                  'Không có đơn hàng nào ở trạng thái này',
                                  style: TextStyle(
                                    color: AppColors.textSub,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final order = filtered[index];
                              return AdminOrderManageCard(
                                order: order,
                                isUpdating: state.updatingOrderId == order.id,
                                onUpdateStatus: (nextStatus) async {
                                  final err = await context
                                      .read<AdminOrdersCubit>()
                                      .updateStatus(order.id, nextStatus);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          err ?? 'Đã cập nhật trạng thái đơn!',
                                        ),
                                        backgroundColor: err == null
                                            ? const Color(0xFF16A34A)
                                            : Colors.redAccent,
                                      ),
                                    );
                                  }
                                },
                                onCancelOrder: () async {
                                  final err = await context
                                      .read<AdminOrdersCubit>()
                                      .updateStatus(
                                        order.id,
                                        'cancelled',
                                        cancelReason: 'Quán tạm hết món',
                                      );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content:
                                            Text(err ?? 'Đã hủy đơn hàng!'),
                                        backgroundColor: err == null
                                            ? AppColors.primaryRust
                                            : Colors.redAccent,
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                          ),
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
