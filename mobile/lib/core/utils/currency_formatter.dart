class CurrencyFormatter {
  /// Format số tiền sang chuỗi tiền Việt Nam (VD: 55000 -> "55.000")
  static String format(double amount) {
    final int value = amount.round();
    final String str = value.toString();
    final StringBuffer buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write('.');
      }
    }
    return buffer.toString().split('').reversed.join('');
  }

  /// Format kèm ký hiệu đ (VD: 55000 -> "55.000đ")
  static String formatVnd(double amount) {
    return '${format(amount)}đ';
  }
}
