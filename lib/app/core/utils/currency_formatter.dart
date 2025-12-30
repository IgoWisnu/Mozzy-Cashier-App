import 'package:intl/intl.dart';

/// Currency formatting utilities
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _defaultFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static final NumberFormat _compactFormatter = NumberFormat.compactCurrency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  /// Format amount as currency (e.g., "Rp 50.000")
  static String format(num amount) {
    return _defaultFormatter.format(amount);
  }

  /// Format amount as compact currency (e.g., "Rp 50K")
  static String formatCompact(num amount) {
    return _compactFormatter.format(amount);
  }

  /// Format with custom symbol
  static String formatWithSymbol(num amount, String symbol) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: symbol,
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  /// Parse currency string to number
  static num? parse(String value) {
    try {
      final cleaned = value.replaceAll(RegExp(r'[^0-9]'), '');
      return num.tryParse(cleaned);
    } catch (e) {
      return null;
    }
  }
}
