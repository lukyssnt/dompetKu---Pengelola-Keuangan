import 'package:intl/intl.dart';

/// Format a number as Indonesian Rupiah
String formatRupiah(double amount, {bool showSign = false}) {
  final formatter = NumberFormat('#,##0', 'id_ID');
  final formatted = formatter.format(amount.abs());
  final prefix = showSign ? (amount >= 0 ? '+' : '-') : (amount < 0 ? '-' : '');
  return '${prefix}Rp $formatted';
}

/// Format a date for display
String formatDate(DateTime date) {
  return DateFormat('dd MMM yyyy', 'id_ID').format(date);
}

/// Format a date with time
String formatDateTime(DateTime date) {
  return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(date);
}

/// Format relative date (Hari Ini, Kemarin, etc.)
String formatRelativeDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final dateOnly = DateTime(date.year, date.month, date.day);

  final diff = today.difference(dateOnly).inDays;

  if (diff == 0) return 'Hari Ini';
  if (diff == 1) return 'Kemarin';
  if (diff < 7) return '$diff hari lalu';
  return formatDate(date);
}

/// Get icon for account type
String getAccountIcon(String type) {
  switch (type) {
    case 'cash':
      return '💵';
    case 'bank':
      return '🏦';
    case 'ewallet':
      return '📱';
    default:
      return '💰';
  }
}

/// Get label for fund type
String getFundTypeLabel(String fundType) {
  switch (fundType) {
    case 'pribadi':
      return 'Dana Pribadi';
    case 'modal':
      return 'Uang Modal';
    case 'titipan':
      return 'Uang Titipan';
    default:
      return 'Lainnya';
  }
}
