import 'package:intl/intl.dart';

abstract final class DateFormatter {
  static const _locale = 'id_ID';

  /// Sab, 14 Feb 2027
  static String short(DateTime d) => DateFormat('EEE, d MMM yyyy', _locale).format(d);

  /// Sabtu, 14 Februari 2027
  static String full(DateTime d) => DateFormat('EEEE, d MMMM yyyy', _locale).format(d);

  /// 19:30
  static String time(DateTime d) => DateFormat('HH:mm', _locale).format(d);

  /// 14 Feb 2027 • 19:30
  static String dateTime(DateTime d) => DateFormat('d MMM yyyy • HH:mm', _locale).format(d);

  /// FEB
  static String monthShort(DateTime d) => DateFormat('MMM', _locale).format(d).toUpperCase();

  /// 14
  static String day(DateTime d) => DateFormat('d', _locale).format(d);

  /// "2 jam lalu"
  static String relative(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    return short(d);
  }

  /// 09:59 atau 1:02:03
  static String countdown(Duration d) {
    if (d.isNegative) return '00:00';
    String two(int n) => n.toString().padLeft(2, '0');
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }
}
