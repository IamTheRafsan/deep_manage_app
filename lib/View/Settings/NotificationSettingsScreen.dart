import 'package:deep_manage_app/Service/LocalNotificationService.dart';
import 'package:deep_manage_app/Service/NotificationPreferencesService.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';

/// Settings screen for notification preferences.
/// Only two types are available:
///   1. Low Stock Alert — fires after a sale reduces product stock below threshold.
///   2. Daily Sales Summary — scheduled daily at 11:00 PM Bangladesh time.
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _lowStockEnabled = true;
  int _lowStockThreshold = NotificationPreferencesService.defaultLowStockThreshold;
  bool _dailySummaryEnabled = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final lowStock =
        await NotificationPreferencesService.get(NotificationPrefKeys.lowStock);
    final threshold = await NotificationPreferencesService.getThreshold();
    final dailySummary = await NotificationPreferencesService.get(
        NotificationPrefKeys.dailySummary);
    if (mounted) {
      setState(() {
        _lowStockEnabled = lowStock;
        _lowStockThreshold = threshold;
        _dailySummaryEnabled = dailySummary;
        _loading = false;
      });
    }
  }

  Future<void> _toggleLowStock(bool value) async {
    await NotificationPreferencesService.set(NotificationPrefKeys.lowStock, value);
    setState(() => _lowStockEnabled = value);
  }

  Future<void> _toggleDailySummary(bool value) async {
    await NotificationPreferencesService.set(
        NotificationPrefKeys.dailySummary, value);
    setState(() => _dailySummaryEnabled = value);
    if (value) {
      // Re-schedule at 11pm Bangladesh time
      await LocalNotificationService.scheduleDailySummary();
    } else {
      await LocalNotificationService.cancelDailySummary();
    }
  }

  Future<void> _setThreshold(int value) async {
    final clamped = value.clamp(1, 999);
    await NotificationPreferencesService.setThreshold(clamped);
    setState(() => _lowStockThreshold = clamped);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return GlobalScaffold(
      title: l10n.notificationSettings,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    l10n.notificationIntro,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      height: 1.5,
                    ),
                  ),
                ),

                // ─── Low Stock Alert ───────────────────────────────────────
                _buildCard(
                  icon: Icons.inventory_2_outlined,
                  title: l10n.lowStockAlerts,
                  subtitle: l10n.lowStockDesc,
                  enabled: _lowStockEnabled,
                  onToggle: _toggleLowStock,
                  extra: _lowStockEnabled
                      ? _buildThresholdRow(l10n)
                      : null,
                ),

                const SizedBox(height: 4),

                // ─── Daily Sales Summary ───────────────────────────────────
                _buildCard(
                  icon: Icons.bar_chart_rounded,
                  title: l10n.dailySummary,
                  subtitle: l10n.dailySummaryDesc,
                  enabled: _dailySummaryEnabled,
                  onToggle: _toggleDailySummary,
                ),

                const SizedBox(height: 20),

                // ─── Info Note ─────────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: color.primaryColor.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: color.primaryColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: color.primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.localNotificationNote,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade800,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool enabled,
    required ValueChanged<bool> onToggle,
    Widget? extra,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: color.primaryColor,
                size: 22,
              ),
            ),
            title: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: enabled ? Colors.black87 : Colors.grey.shade500,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
            ),
            trailing: Switch.adaptive(
              value: enabled,
              activeThumbColor: color.primaryColor,
              activeTrackColor: color.primaryColor.withValues(alpha: 0.5),
              onChanged: onToggle,
            ),
          ),
          if (extra != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: extra,
            ),
        ],
      ),
    );
  }

  Widget _buildThresholdRow(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.primaryColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.primaryColor.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Icon(Icons.tune_rounded, size: 18, color: color.primaryColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.lowStockThresholdLabel,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          // Decrement
          _thresholdButton(
            icon: Icons.remove,
            onTap: () => _setThreshold(_lowStockThreshold - 1),
            enabled: _lowStockThreshold > 1,
          ),
          // Value display
          Container(
            width: 44,
            alignment: Alignment.center,
            child: Text(
              '$_lowStockThreshold',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color.primaryColor,
              ),
            ),
          ),
          // Increment
          _thresholdButton(
            icon: Icons.add,
            onTap: () => _setThreshold(_lowStockThreshold + 1),
            enabled: _lowStockThreshold < 999,
          ),
        ],
      ),
    );
  }

  Widget _thresholdButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool enabled,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: enabled
              ? color.primaryColor.withValues(alpha: 0.12)
              : Colors.grey.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? color.primaryColor : Colors.grey.shade400,
        ),
      ),
    );
  }
}
