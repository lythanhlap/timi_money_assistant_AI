import 'package:intl/intl.dart';

class CurrencyHelper {
  CurrencyHelper._();

  static final NumberFormat _vndFormat = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: '₫',
    decimalDigits: 0,
  );

  static String formatVnd(num value) {
    return _vndFormat.format(value);
  }
}