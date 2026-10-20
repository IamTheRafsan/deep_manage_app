import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'NotificationPreferencesService.dart';

/// Handles initializing and firing local (on-device) push notifications.
/// - Low Stock: fired immediately after a sale reduces stock below threshold.
/// - Daily Summary: scheduled daily at 23:00 Bangladesh time (Asia/Dhaka).
/// No internet or Firebase account is required — works 100% offline.
class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  // Notification channel IDs
  static const String _lowStockChannelId = 'shopaide_low_stock';
  static const String _dailySummaryChannelId = 'shopaide_daily_summary';

  // Fixed notification IDs
  static const int _lowStockNotifId = 1001;
  static const int _dailySummaryNotifId = 1002;

  /// Call once at app startup (in main.dart).
  static Future<void> initialize() async {
    if (_initialized) return;
    try {
      // Initialize timezone database
      tz_data.initializeTimeZones();

      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );

      await _plugin.initialize(initSettings);

      _initialized = true;
    } catch (e) {
      if (kDebugMode) print('[LocalNotificationService] init error: $e');
    }
  }

  static Future<void> requestPermission() async {
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (_) {}
  }

  // ─── Low Stock Alert ────────────────────────────────────────────────────────

  /// Checks preference and fires a system notification if low stock.
  /// Call this after every sale is successfully created.
  static Future<void> checkAndShowLowStockAlert({
    required String productName,
    required double currentStock,
    String unit = '',
  }) async {
    final enabled = await NotificationPreferencesService.get(
        NotificationPrefKeys.lowStock);
    if (!enabled) return;

    final threshold = await NotificationPreferencesService.getThreshold();
    if (currentStock > threshold) return;

    final unitStr = unit.isNotEmpty ? ' $unit' : '';
    await _plugin.show(
      _lowStockNotifId,
      '⚠️ স্টক কম সতর্কবার্তা!',
      '$productName — মাত্র ${currentStock.toStringAsFixed(currentStock.truncateToDouble() == currentStock ? 0 : 1)}$unitStr বাকি আছে',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _lowStockChannelId,
          'কম স্টকের নোটিফিকেশন',
          channelDescription: 'পণ্যের স্টক কমে গেলে প্রাপ্ত নোটিফিকেশন',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }

  // ─── Daily Sales Summary — scheduled at 23:00 Asia/Dhaka ───────────────────

  /// Schedules (or re-schedules) a daily summary notification at 11 PM Bangladesh time.
  /// Safe to call multiple times — cancels the previous schedule first.
  static Future<void> scheduleDailySummary() async {
    final enabled = await NotificationPreferencesService.get(
        NotificationPrefKeys.dailySummary);
    if (!enabled) return;

    // Cancel any existing scheduled notification before re-scheduling
    await _plugin.cancel(_dailySummaryNotifId);

    final dhaka = tz.getLocation('Asia/Dhaka');
    final now = tz.TZDateTime.now(dhaka);
    var scheduled = tz.TZDateTime(dhaka, now.year, now.month, now.day, 23, 0, 0);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    try {
      await _plugin.zonedSchedule(
        _dailySummaryNotifId,
        '📊 আজকের বিক্রয় সারসংক্ষেপ',
        'আজকের মোট বিক্রয় ও অর্ডারের বিবরণ দেখতে অ্যাপ খুলুন।',
        scheduled,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _dailySummaryChannelId,
            'দৈনিক বিক্রয় সারসংক্ষেপ',
            channelDescription: 'প্রতিদিন রাত ১১টায় বিক্রয় সারসংক্ষেপের নোটিফিকেশন',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            icon: '@mipmap/ic_launcher',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time, // repeats daily at same time
      );
    } catch (e) {
      if (kDebugMode) {
        print('[LocalNotificationService] scheduleDailySummary error: $e');
      }
    }
  }

  /// Cancels the daily summary scheduled notification.
  static Future<void> cancelDailySummary() async {
    await _plugin.cancel(_dailySummaryNotifId);
  }
}
