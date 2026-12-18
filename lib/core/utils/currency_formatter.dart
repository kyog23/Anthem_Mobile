import 'package:intl/intl.dart';

abstract final class CurrencyFormatter {
  static final NumberFormat _idr =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  static final NumberFormat _compact = NumberFormat.compact(locale: 'id_ID');

  /// 1250000 -> "Rp 1.250.000"
  static String rupiah(num value) => _idr.format(value);

  /// 1250000 -> "1,3 jt"
  static String compact(num value) => _compact.format(value);
}
