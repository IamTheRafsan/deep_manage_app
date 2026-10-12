import 'package:shared_preferences/shared_preferences.dart';

/// Keys for notification preference toggles and settings stored in SharedPreferences.
class NotificationPrefKeys {
  static const String lowStock = 'notif_low_stock';
  static const String lowStockThreshold = 'notif_low_stock_threshold';
  static const String dailySummary = 'notif_daily_summary';
}

/// Reads and writes per-notification on/off preferences and settings to SharedPreferences.
class NotificationPreferencesService {
  static const int defaultLowStockThreshold = 5;

  static Future<bool> get(String key, {bool defaultValue = true}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key) ?? defaultValue;
  }

  static Future<void> set(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  static Future<int> getThreshold() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(NotificationPrefKeys.lowStockThreshold) ??
        defaultLowStockThreshold;
  }

  static Future<void> setThreshold(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(NotificationPrefKeys.lowStockThreshold, value);
  }

  static Future<Map<String, dynamic>> getAll() async {
    return {
      NotificationPrefKeys.lowStock: await get(NotificationPrefKeys.lowStock),
      NotificationPrefKeys.lowStockThreshold: await getThreshold(),
      NotificationPrefKeys.dailySummary: await get(NotificationPrefKeys.dailySummary),
    };
  }
}
