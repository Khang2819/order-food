import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../cubit/admin_vouchers_cubit.dart';
import '../cubit/admin_vouchers_state.dart';
import 'admin_create_voucher_screen.dart';

class AdminVouchersScreen extends StatelessWidget {
  const AdminVouchersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminVouchersCubit()..loadVouchers(),
      child: const _AdminVouchersView(),
    );
  }
}

class _AdminVouchersView extends StatelessWidget {
  const _AdminVouchersView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Quản lý Khuyến mãi',
          style: TextStyle(
            color: AppColors.textMain,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'admin_vouchers_fab',
        backgroundColor: AppColors.primaryRust,
        onPressed: () async {
          final created = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminCreateVoucherScreen(),
            ),
          );
          if (created == true && context.mounted) {
            context.read<AdminVouchersCubit>().loadVouchers();
          }
        },
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Tạo mã giảm giá',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
      body: BlocBuilder<AdminVouchersCubit, AdminVouchersState>(
        builder: (context, state) {
          if (state is AdminVouchersLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryRust),
            );
          }

          if (state is AdminVouchersLoaded) {
            if (state.vouchers.isEmpty) {
              return const Center(
                child: Text(
                  'Chưa có mã giảm giá nào.\nBấm nút "+ Tạo mã giảm giá" bên dưới!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSub, fontSize: 14),
                ),
              );
            }

            return RefreshIndicator(
              color: AppColors.primaryRust,
              onRefresh: () =>
                  context.read<AdminVouchersCubit>().loadVouchers(),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.vouchers.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final v = state.vouchers[index];
                  final voucherId = (v['_id'] ?? v['id'] ?? '').toString();
                  final isActive = v['isActive'] != false;
                  final discountVal = (v['discountValue'] ?? 0).toDouble();
                  final isPercent = v['discountType'] == 'percent';
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFEEEEEE)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color:
                                isActive
                                    ? AppColors.primaryLight
                                    : const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.confirmation_number_rounded,
                            color:
                                isActive
                                    ? AppColors.primaryRust
                                    : AppColors.textHint,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                v['code'] ?? '',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w900,
                                  color:
                                      isActive
                                          ? AppColors.primaryRust
                                          : AppColors.textHint,
                                ),
                              ),
                              Text(
                                v['title'] ?? '',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textMain,
                                ),
                              ),
                              Text(
                                isPercent
                                    ? 'Giảm ${discountVal.toInt()}%'
                                    : 'Giảm ${CurrencyFormatter.formatVnd(discountVal)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSub,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: isActive,
                          activeColor: AppColors.primaryRust,
                          onChanged: (_) async {
                            final err = await context
                                .read<AdminVouchersCubit>()
                                .toggleVoucherActive(v);
                            if (err != null && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(err),
                                  backgroundColor: const Color(0xFFDC2626),
                                ),
                              );
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFFDC2626),
                            size: 20,
                          ),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                title: const Text(
                                  'Xóa mã giảm giá',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                content: Text(
                                  'Bạn có chắc muốn xóa mã "${v['code']}" không?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text(
                                      'Hủy',
                                      style: TextStyle(color: AppColors.textSub),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text(
                                      'Xóa',
                                      style: TextStyle(
                                        color: Color(0xFFDC2626),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true && context.mounted) {
                              final err = await context
                                  .read<AdminVouchersCubit>()
                                  .deleteVoucher(voucherId);
                              if (err != null && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(err),
                                    backgroundColor: const Color(0xFFDC2626),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
