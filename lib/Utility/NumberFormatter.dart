import 'package:intl/intl.dart';

/// Number/currency formatting shared by the dashboard and overview screens.
///
/// Dashboard cards are narrow (roughly half a phone screen), so a raw value
/// like "৳ 1284500.00" is ~11 characters wider than the card can show and gets
/// ellipsised into uselessness. [compactMoney] keeps those figures readable at
/// any width; [money] is for places with a full row to spend.
class NumberFormatter {
  static const String currencySymbol = '৳';

  static final NumberFormat _decimal = NumberFormat('#,##0.00');
  static final NumberFormat _integer = NumberFormat('#,##0');
  static final NumberFormat _compact = NumberFormat('#,##0.#');

  /// Full precision with thousands separators: `৳ 1,284,500.00`.
  static String money(num value) {
    if (!value.isFinite) return '$currencySymbol 0.00';
    return '$currencySymbol ${_decimal.format(value)}';
  }

  /// Abbreviated for tight spaces: `৳ 1.3M`, `৳ 12.5K`, `৳ 840`.
  ///
  /// Pair with a [Tooltip] showing [money] so the exact figure stays reachable.
  static String compactMoney(num value) {
    if (!value.isFinite) return '$currencySymbol 0';
    return '$currencySymbol ${compact(value)}';
  }

  /// Abbreviated plain number in South Asian / Bangladeshi scale: `1.3Cr`, `12.5L`, `15K`, `840`.
  static String compact(num value) {
    if (!value.isFinite) return '0';

    final double abs = value.abs().toDouble();
    final String sign = value < 0 ? '-' : '';

    // 1 Crore = 10,000,000 (10 Million)
    if (abs >= 10000000) {
      return '$sign${_compact.format(abs / 10000000)}Cr';
    }
    // 1 Lac = 100,000 (100 Thousand)
    if (abs >= 100000) {
      return '$sign${_compact.format(abs / 100000)}L';
    }
    // 1 Thousand = 1,000
    if (abs >= 1000) {
      return '$sign${_compact.format(abs / 1000)}K';
    }
    return '$sign${_compact.format(abs)}';
  }

  /// Drops the decimal part when a value is whole: `12` not `12.00`.
  static String quantity(num value) {
    if (!value.isFinite) return '0';
    if (value == value.truncate()) return _integer.format(value);
    return _decimal.format(value);
  }
}
