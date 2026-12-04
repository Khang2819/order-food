import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../cubit/admin_vouchers_cubit.dart';
import '../cubit/admin_vouchers_state.dart';
import 'widgets/admin_voucher_preview_card.dart';

class AdminCreateVoucherScreen extends StatelessWidget {
  const AdminCreateVoucherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminVouchersCubit(),
      child: const _AdminCreateVoucherView(),
    );
  }
}

class _AdminCreateVoucherView extends StatefulWidget {
  const _AdminCreateVoucherView();

  @override
  State<_AdminCreateVoucherView> createState() =>
      _AdminCreateVoucherViewState();
}

class _AdminCreateVoucherViewState extends State<_AdminCreateVoucherView> {
  final _titleCtrl = TextEditingController(text: 'Ưu đãi giờ vàng trưa');
  final _codeCtrl = TextEditingController(text: 'FOODHUB30K');
  final _discountCtrl = TextEditingController(text: '30000');
  final _minOrderCtrl = TextEditingController(text: '120000');
  final _usageLimitCtrl = TextEditingController(text: '200');
  final _limitPerUserCtrl = TextEditingController(text: '1');

  int _discountTypeIndex = 0; // 0: Giảm tiền, 1: Theo %, 2: Freeship
  int _scopeIndex = 0; // 0: Toàn bộ thực đơn, 1: Cơm tấm, 2: Món nước
  bool _isActive = true;

  DateTime _startDate = DateTime(2026, 12, 3);
  DateTime _endDate = DateTime(2026, 12, 31);

  @override
  void dispose() {
    _titleCtrl.dispose();
    _codeCtrl.dispose();
    _discountCtrl.dispose();
    _minOrderCtrl.dispose();
    _usageLimitCtrl.dispose();
    _limitPerUserCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  void _generateRandomCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rnd = Random();
    final suffix = List.generate(4, (_) => chars[rnd.nextInt(chars.length)]).join();
    setState(() => _codeCtrl.text = 'FOOD$suffix');
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _submitVoucher() async {
    final code = _codeCtrl.text.trim().toUpperCase();
    final title = _titleCtrl.text.trim();
    if (code.isEmpty || title.isEmpty) {
      _showSnack('Vui lòng nhập tên chương trình và mã giảm giá', isError: true);
      return;
    }

    final payload = {
      'code': code,
      'title': title,
      'discountType': _discountTypeIndex == 1 ? 'percent' : 'fixed',
      'discountValue': double.tryParse(_discountCtrl.text.trim()) ?? 0,
      'minOrderAmount': double.tryParse(_minOrderCtrl.text.trim()) ?? 0,
      'usageLimit': int.tryParse(_usageLimitCtrl.text.trim()),
      'limitPerUser': int.tryParse(_limitPerUserCtrl.text.trim()) ?? 1,
      'startDate': _startDate.toIso8601String(),
      'endDate': _endDate.toIso8601String(),
      'isActive': _isActive,
    };

    final err = await context.read<AdminVouchersCubit>().createVoucher(payload);
    if (!mounted) return;
    if (err == null) {
      _showSnack('Phát hành mã giảm giá thành công!', isError: false);
      Navigator.pop(context, true);
    } else {
      _showSnack(err, isError: true);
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
    final discountVal = double.tryParse(_discountCtrl.text.trim()) ?? 0;
    final minOrderVal = double.tryParse(_minOrderCtrl.text.trim()) ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textMain),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tạo mã giảm giá',
              style: TextStyle(
                color: AppColors.textMain,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'Quán Cơm Tấm Sài Gòn - Q.1',
              style: TextStyle(color: AppColors.textSub, fontSize: 11.5),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: AppColors.primaryRust,
              child: const Text(
                'SG',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                children: [
                  // 1. Thẻ xem trước
                  AdminVoucherPreviewCard(
                    code: _codeCtrl.text,
                    discountTypeIndex: _discountTypeIndex,
                    discountValue: discountVal,
                    minOrder: minOrderVal,
                  ),
                  const SizedBox(height: 14),

                  // 2. Thông tin cơ bản
                  _buildSectionCard(
                    title: 'Thông tin cơ bản',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Tên chương trình'),
                        _buildInput(_titleCtrl, onChanged: (_) => setState(() {})),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildLabel('Mã giảm giá'),
                            GestureDetector(
                              onTap: _generateRandomCode,
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.autorenew_rounded,
                                    size: 14,
                                    color: AppColors.primaryRust,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Tạo ngẫu nhiên',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryRust,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        _buildInput(
                          _codeCtrl,
                          prefixIcon: Icons.local_offer_outlined,
                          uppercase: true,
                          onChanged: (_) => setState(() {}),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 3. Mức giảm & Điều kiện
                  _buildSectionCard(
                    title: 'Mức giảm & Điều kiện',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AdminDiscountTypeToggle(
                          selectedIndex: _discountTypeIndex,
                          onChanged: (idx) =>
                              setState(() => _discountTypeIndex = idx),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabel(
                                    _discountTypeIndex == 1
                                        ? 'Phần trăm giảm (%)'
                                        : 'Số tiền giảm (đ)',
                                  ),
                                  _buildInput(
                                    _discountCtrl,
                                    isNumber: true,
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabel('Đơn tối thiểu (đ)'),
                                  _buildInput(
                                    _minOrderCtrl,
                                    isNumber: true,
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 4. Số lượng & Thời hạn
                  _buildSectionCard(
                    title: 'Số lượng & Thời hạn',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabel('Tổng lượt dùng'),
                                  _buildInput(_usageLimitCtrl, isNumber: true),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabel('Lượt / khách'),
                                  _buildInput(_limitPerUserCtrl, isNumber: true),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDateBox(
                                label: 'Ngày bắt đầu',
                                text: _formatDate(_startDate),
                                onTap: () => _pickDate(isStart: true),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildDateBox(
                                label: 'Ngày kết thúc',
                                text: _formatDate(_endDate),
                                onTap: () => _pickDate(isStart: false),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _buildLabel('Phạm vi áp dụng'),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          children: ['Toàn bộ thực đơn', 'Cơm tấm', 'Món nước']
                              .asMap()
                              .entries
                              .map((entry) {
                            final selected = _scopeIndex == entry.key;
                            return ChoiceChip(
                              label: Text(entry.value),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _scopeIndex = entry.key),
                              selectedColor: AppColors.primaryRust,
                              backgroundColor: const Color(0xFFF3F4F6),
                              showCheckmark: false,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : AppColors.textSub,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide.none,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 5. Kích hoạt ngay
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFEEEEEE)),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Kích hoạt mã ngay sau khi tạo',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textMain,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Hiển thị trên trang đặt món của khách hàng',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSub,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Checkbox(
                          value: _isActive,
                          activeColor: AppColors.primaryRust,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          onChanged: (v) =>
                              setState(() => _isActive = v ?? true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),

          // 6. Nút Phát hành mã giảm giá cố định dưới cùng
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
            ),
            child: SafeArea(
              child: BlocBuilder<AdminVouchersCubit, AdminVouchersState>(
                builder: (context, state) {
                  final isSubmitting =
                      state is AdminVouchersLoaded && state.isSubmitting;
                  return SizedBox(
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
                      onPressed: isSubmitting ? null : _submitVoucher,
                      child: isSubmitting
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
                                  Icons.confirmation_number_outlined,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Phát hành mã giảm giá',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textMain,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textSub,
        ),
      ),
    );
  }

  Widget _buildInput(
    TextEditingController controller, {
    IconData? prefixIcon,
    bool isNumber = false,
    bool uppercase = false,
    ValueChanged<String>? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        textCapitalization: uppercase
            ? TextCapitalization.characters
            : TextCapitalization.sentences,
        onChanged: onChanged,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textMain,
        ),
        decoration: InputDecoration(
          prefixIcon: prefixIcon != null
              ? Icon(prefixIcon, size: 18, color: AppColors.textSub)
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildDateBox({
    required String label,
    required String text,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMain,
                  ),
                ),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppColors.textMain,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
