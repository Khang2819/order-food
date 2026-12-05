import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/order_repository.dart';
import '../models/order_model.dart';

class PaymentQrScreen extends StatefulWidget {
  final OrderModel order;

  const PaymentQrScreen({super.key, required this.order});

  @override
  State<PaymentQrScreen> createState() => _PaymentQrScreenState();
}

class _PaymentQrScreenState extends State<PaymentQrScreen> {
  // Cấu hình tài khoản nhận VietQR (có thể đổi sang ngân hàng/STK của bạn)
  static const String _bankId = 'MB';
  static const String _bankName = 'MB Bank (Quân Đội)';
  static const String _accountNo = '0364794543';
  static const String _accountName = 'NGUYEN VAN KHANG';

  late Timer _timer;
  int _remainingSeconds = 600; // 10 phút
  bool _isConfirming = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _shortOrderCode {
    final id = widget.order.id;
    return id.length > 6 ? id.substring(id.length - 6).toUpperCase() : id.toUpperCase();
  }

  String get _transferContent => 'BEPVIET $_shortOrderCode';

  String get _vietQrUrl {
    final amount = widget.order.totalAmount.toInt();
    return 'https://img.vietqr.io/image/$_bankId-$_accountNo-compact2.png'
        '?amount=$amount'
        '&addInfo=${Uri.encodeComponent(_transferContent)}'
        '&accountName=${Uri.encodeComponent(_accountName)}';
  }

  String get _formattedCountdown {
    final mins = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _copyText(String label, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã sao chép $label: $text'),
        backgroundColor: AppColors.primaryRust,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _confirmPayment() async {
    setState(() => _isConfirming = true);
    final ok = await OrderRepository().confirmPayment(widget.order.id);
    if (!mounted) return;
    setState(() => _isConfirming = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Xác nhận thanh toán thành công!'),
          backgroundColor: Color(0xFF16A34A),
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không thể xác nhận lúc này, vui lòng thử lại!'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.textMain),
          onPressed: () => Navigator.pop(context, false),
        ),
        title: const Text(
          'Thanh Toán VietQR',
          style: TextStyle(
            color: AppColors.textMain,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.timer_outlined,
                    color: Color(0xFFD97706),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Quét bằng App Ngân hàng hoặc MoMo',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF92400E),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _formattedCountdown,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFD97706),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Thẻ mã QR chính
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFEEEEEE)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x08000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    CurrencyFormatter.formatVnd(widget.order.totalAmount),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primaryRust,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Phương thức: ${widget.order.paymentMethodLabel}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSub,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 240,
                      height: 240,
                      color: const Color(0xFFF9FAFB),
                      child: Image.network(
                        _vietQrUrl,
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryRust,
                            ),
                          );
                        },
                        errorBuilder: (_, __, ___) => const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'Không tải được ảnh QR.\nVui lòng chuyển khoản theo thông tin bên dưới.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSub,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  const SizedBox(height: 12),
                  _buildCopyRow('Ngân hàng', _bankName, null),
                  _buildCopyRow('Chủ tài khoản', _accountName, null),
                  _buildCopyRow('Số tài khoản', _accountNo, _accountNo),
                  _buildCopyRow(
                    'Nội dung CK',
                    _transferContent,
                    _transferContent,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryRust,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                onPressed: _isConfirming ? null : _confirmPayment,
                icon:
                    _isConfirming
                        ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                        : const Icon(Icons.check_circle_outline_rounded),
                label: Text(
                  _isConfirming ? 'Đang xác nhận...' : 'Tôi đã thanh toán',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Thanh toán sau',
                style: TextStyle(
                  color: AppColors.textSub,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCopyRow(String label, String value, String? copyValue) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSub,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.textMain,
            ),
          ),
          if (copyValue != null) ...[
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () => _copyText(label, copyValue),
              child: const Icon(
                Icons.copy_rounded,
                size: 16,
                color: AppColors.primaryRust,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
