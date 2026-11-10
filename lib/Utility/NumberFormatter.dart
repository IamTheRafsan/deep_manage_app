import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Number/currency formatting shared by the dashboard and overview screens.
///
/// Dashboard cards are narrow (roughly half a phone screen), so a raw value
/// like "৳ 1284500.00" is ~11 characters wider than the card can show and gets
/// ellipsised into uselessness. [compactMoney] keeps those figures readable at
/// any width; [money] is for places with a full row to spend.
///
/// Supports South Asian scale (হাজার / লাখ / কোটি / Thousand / Lakh / Crore)
/// and seamlessly switches between Bengali and English representations.
class NumberFormatter {
  static const String currencySymbol = '৳';

  /// English Western decimal formatting
  static final NumberFormat _decimalEn = NumberFormat('#,##0.00');
  static final NumberFormat _integerEn = NumberFormat('#,##0');
  static final NumberFormat _compactEn = NumberFormat('#,##0.#');

  /// Global locale code (default: 'bn')
  static String currentLocaleCode = 'bn';

  /// Whether current active locale is Bengali
  static bool get isBengali => currentLocaleCode.toLowerCase().startsWith('bn');

  /// Full precision with thousands separators: `৳ 1,284,500.00` or `৳ ১,২৮৪,৫০০.০০`.
  static String money(num value, {BuildContext? context, bool? isBn}) {
    if (!value.isFinite) return '$currencySymbol 0.00';
    final bn = isBn ?? (context != null ? _isContextBengali(context) : isBengali);
    final formatted = _decimalEn.format(value);
    return bn ? '$currencySymbol ${_toBengaliDigits(formatted)}' : '$currencySymbol $formatted';
  }

  /// Abbreviated for tight spaces: `৳ 1.3M`, `৳ 12.5K`, `৳ 840` or `৳ ১.৩ কোটি`, `৳ ১২.৫ লাখ`, `৳ ১৫ হাজার`.
  ///
  /// Pair with a [Tooltip] showing [money] so the exact figure stays reachable.
  static String compactMoney(num value, {BuildContext? context, bool? isBn}) {
    if (!value.isFinite) return isBengali ? '$currencySymbol ০' : '$currencySymbol 0';
    return '$currencySymbol ${compact(value, context: context, isBn: isBn)}';
  }

  /// Abbreviated plain number in South Asian / Bangladeshi scale:
  /// - Bengali: `১.৩ কোটি`, `১২.৫ লাখ`, `১৫ হাজার`, `৮৪০`
  /// - English: `1.3Cr`, `12.5L`, `15K`, `840`
  static String compact(num value, {BuildContext? context, bool? isBn}) {
    if (!value.isFinite) return isBengali ? '০' : '0';

    final bn = isBn ?? (context != null ? _isContextBengali(context) : isBengali);
    final double abs = value.abs().toDouble();
    final String sign = value < 0 ? '-' : '';

    String numPart;
    String suffix;

    // 1 Crore = 10,000,000 (10 Million)
    if (abs >= 10000000) {
      numPart = _compactEn.format(abs / 10000000);
      suffix = bn ? ' কোটি' : 'Cr';
    }
    // 1 Lakh / Lac = 100,000 (100 Thousand)
    else if (abs >= 100000) {
      numPart = _compactEn.format(abs / 100000);
      suffix = bn ? ' লাখ' : 'L';
    }
    // 1 Thousand = 1,000
    else if (abs >= 1000) {
      numPart = _compactEn.format(abs / 1000);
      suffix = bn ? ' হাজার' : 'K';
    } else {
      numPart = _compactEn.format(abs);
      suffix = '';
    }

    if (bn) {
      numPart = _toBengaliDigits(numPart);
    }

    return '$sign$numPart$suffix';
  }

  /// Drops the decimal part when a value is whole: `12` not `12.00`.
  static String quantity(num value, {BuildContext? context, bool? isBn}) {
    if (!value.isFinite) return isBengali ? '০' : '0';
    final bn = isBn ?? (context != null ? _isContextBengali(context) : isBengali);

    final rawFormatted = value == value.truncate()
        ? _integerEn.format(value)
        : _decimalEn.format(value);

    return bn ? _toBengaliDigits(rawFormatted) : rawFormatted;
  }

  /// Helper to convert English digits (0-9) to Bengali digits (০-৯)
  static String _toBengaliDigits(String input) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const bengali = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    for (int i = 0; i < english.length; i++) {
      input = input.replaceAll(english[i], bengali[i]);
    }
    return input;
  }

  /// Inspects BuildContext locale if available
  static bool _isContextBengali(BuildContext context) {
    try {
      final locale = Localizations.localeOf(context);
      return locale.languageCode == 'bn';
    } catch (_) {
      return isBengali;
    }
  }
}
