import 'package:intl/intl.dart';

class TrDate {
  TrDate._();
  static String format(DateTime dt) =>
      DateFormat('d MMM yyyy', 'tr_TR').format(dt);

  static String formatFull(DateTime dt) =>
      DateFormat('d MMMM yyyy', 'tr_TR').format(dt);

  static String monthsToText(int months) {
    if (months <= 0) return '—';
    final y = months ~/ 12;
    final m = months % 12;
    if (y == 0) return '$m ay';
    if (m == 0) return '$y yıl';
    return '$y yıl $m ay';
  }
}
