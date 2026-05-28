import 'package:intl/intl.dart';
import 'package:flutter/services.dart';

class Formatters {
  // Shared currency formatter for IDR
  static final NumberFormat currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  /// Formats double value to IDR Currency representation (e.g. Rp100.000)
  static String formatCurrency(double amount) {
    return currency.format(amount);
  }

  /// Formats date to Indonesian Full Date format (e.g. Selasa, 26 Mei 2026)
  static String formatIndonesianDate(DateTime date) {
    final dayNames = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
    final monthNames = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    // weekday returns 1 (Monday) to 7 (Sunday)
    final dayName = dayNames[date.weekday % 7];
    final monthName = monthNames[date.month - 1];
    return '$dayName, ${date.day} $monthName';
  }

  /// Formats date to short day month representation (e.g. 26 Mei)
  static String formatDayMonth(DateTime date) {
    return DateFormat('dd MMM', 'id_ID').format(date);
  }

  /// Formats date to 'yyyy-MM' string format
  static String formatYearMonth(DateTime date) {
    return DateFormat('yyyy-MM').format(date);
  }

  /// Formats date to 'MMMM yyyy' in Indonesian (e.g. Mei 2026)
  static String formatMonthYearIndonesian(DateTime date) {
    return DateFormat('MMMM yyyy', 'id_ID').format(date);
  }
}

class ThousandSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Remove any non-digits
    String cleanString = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    if (cleanString.isEmpty) {
      return newValue.copyWith(text: '', selection: const TextSelection.collapsed(offset: 0));
    }

    double value = double.parse(cleanString);
    final formatter = NumberFormat.decimalPattern('id');
    String newText = formatter.format(value);

    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
