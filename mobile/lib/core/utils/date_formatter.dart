class DateFormatter {
  static String formatOrderDateTime(DateTime? dt) {
    if (dt == null) return '';
    final now = DateTime.now();
    final isToday = dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month;
    final year = dt.year;

    if (isToday) {
      return 'Hôm nay, $day Thg $month, $year • $hour:$minute';
    }
    return '$day Thg $month, $year • $hour:$minute';
  }

  static String formatMonthYear(DateTime? dt) {
    if (dt == null) return '';
    return 'Tháng ${dt.month}, ${dt.year}';
  }
}
