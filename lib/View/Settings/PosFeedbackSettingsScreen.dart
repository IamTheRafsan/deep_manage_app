import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Service/PosFeedbackService.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Settings screen that lets shopkeepers toggle POS Haptic Vibration
/// and Audio Beep Feedback on and off.
class PosFeedbackSettingsScreen extends StatefulWidget {
  const PosFeedbackSettingsScreen({super.key});

  @override
  State<PosFeedbackSettingsScreen> createState() =>
      _PosFeedbackSettingsScreenState();
}

class _PosFeedbackSettingsScreenState extends State<PosFeedbackSettingsScreen> {
  bool _hapticEnabled = true;
  bool _soundEnabled = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final haptic = await PosFeedbackService.isHapticEnabled();
    final sound = await PosFeedbackService.isSoundEnabled();
    if (mounted) {
      setState(() {
        _hapticEnabled = haptic;
        _soundEnabled = sound;
        _loading = false;
      });
    }
  }

  Future<void> _toggleHaptic(bool value) async {
    await PosFeedbackService.setHapticEnabled(value);
    setState(() => _hapticEnabled = value);
    if (value) {
      await PosFeedbackService.triggerFeedback();
    }
  }

  Future<void> _toggleSound(bool value) async {
    await PosFeedbackService.setSoundEnabled(value);
    setState(() => _soundEnabled = value);
    if (value) {
      await PosFeedbackService.triggerFeedback();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return GlobalScaffold(
      title: l10n.posFeedbackSettings,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    l10n.posFeedbackIntro,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      height: 1.5,
                    ),
                  ),
                ),
                _buildToggleTile(
                  title: l10n.posHapticTitle,
                  subtitle: l10n.posHapticDesc,
                  icon: Icons.vibration_rounded,
                  value: _hapticEnabled,
                  onChanged: _toggleHaptic,
                ),
                _buildToggleTile(
                  title: l10n.posSoundTitle,
                  subtitle: l10n.posSoundDesc,
                  icon: Icons.volume_up_rounded,
                  value: _soundEnabled,
                  onChanged: _toggleSound,
                ),
              ],
            ),
    );
  }

  Widget _buildToggleTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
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
      child: ListTile(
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
            color: value ? Colors.black87 : Colors.grey.shade500,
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
          value: value,
          activeColor: color.primaryColor,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
