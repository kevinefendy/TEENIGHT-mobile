import 'package:intl/intl.dart';

class Currency {
  Currency._();

  // Kurs sementara, nantinya diambil dari API
  static double usdRate = 18365;

  static final NumberFormat _usd = NumberFormat.currency(
    locale: 'en_US',
    symbol: '\$',
    decimalDigits: 2,
  );

  static String format(num value) {
    final usd = value / usdRate;
    return _usd.format(usd);
  }
}