import 'package:intl/intl.dart';

class Currency {
  Currency._();

  static final NumberFormat _idr = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  static String format(num value) => _idr.format(value).replaceAll(',00', '');
}
