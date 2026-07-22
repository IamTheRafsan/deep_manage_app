import 'package:flutter/material.dart';

enum PresetType {
  today("Today"),
  yesterday("Yesterday"),
  thisWeek("This Week"),
  lastWeek("Last Week"),
  thisMonth("This Month"),
  lastMonth("Last Month"),
  thisYear("This Year"),
  custom("Custom");

  final String label;
  const PresetType(this.label);
}

class DateRangePresets {
  static DateTimeRange? rangeFor(PresetType type) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (type) {
      case PresetType.today:
        return DateTimeRange(start: today, end: today);
      case PresetType.yesterday:
        final yesterday = today.subtract(const Duration(days: 1));
        return DateTimeRange(start: yesterday, end: yesterday);
      case PresetType.thisWeek:
        // Assuming week starts on Monday
        final monday = today.subtract(Duration(days: today.weekday - 1));
        return DateTimeRange(start: monday, end: today);
      case PresetType.lastWeek:
        final lastMonday = today.subtract(
          Duration(days: today.weekday - 1 + 7),
        );
        final lastSunday = lastMonday.add(const Duration(days: 6));
        return DateTimeRange(start: lastMonday, end: lastSunday);
      case PresetType.thisMonth:
        final firstDayOfMonth = DateTime(today.year, today.month, 1);
        return DateTimeRange(start: firstDayOfMonth, end: today);
      case PresetType.lastMonth:
        final firstDayOfLastMonth = DateTime(today.year, today.month - 1, 1);
        final lastDayOfLastMonth = DateTime(
          today.year,
          today.month,
          0,
        ); // 0th day of current month is last day of previous month
        return DateTimeRange(
          start: firstDayOfLastMonth,
          end: lastDayOfLastMonth,
        );
      case PresetType.thisYear:
        final firstDayOfYear = DateTime(today.year, 1, 1);
        return DateTimeRange(start: firstDayOfYear, end: today);
      case PresetType.custom:
        return null;
    }
  }
}
