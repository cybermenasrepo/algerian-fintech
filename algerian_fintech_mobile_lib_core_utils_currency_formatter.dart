import 'package:intl/intl.dart';

abstract class CurrencyFormatter {
  static final _formatter = NumberFormat('#,###', 'fr_FR');

  /// 24750 → "24 750 DZD"
  static String format(int centimes, {bool showCurrency = true}) {
    final dzd = centimes / 100;
    final whole = dzd.truncate();
    final formatted = _formatter.format(whole);
    return showCurrency ? '$formatted DZD' : formatted;
  }

  /// 24750 → "24 750"
  static String formatNoUnit(int centimes) => format(centimes, showCurrency: false);

  /// 5000 → "+50 DZD", -3240 → "-32 DZD"  (centimes → DZD sign-aware)
  static String formatSigned(int centimes, {bool showCurrency = true}) {
    final dzd = centimes / 100;
    final whole = dzd.truncate();
    final prefix = whole >= 0 ? '+' : '';
    final formatted = _formatter.format(whole.abs());
    final amount = '$prefix${whole < 0 ? '-' : ''}$formatted';
    return showCurrency ? '$amount DZD' : amount;
  }

  /// Parse "5000" → 500000 centimes (user input in DZD whole numbers)
  static int toCentimes(String dzdString) {
    final cleaned = dzdString.replaceAll(RegExp(r'[^\d]'), '');
    final value = int.tryParse(cleaned) ?? 0;
    return value * 100;
  }
}
