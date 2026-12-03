import 'package:flutter/material.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';

/// Summary card at the top of report screens.
///
/// [borderColor] is kept for compatibility; instead of a hard outline it now
/// tints the icon's glow when no [iconBackgroundColor] is given.
class ReportHeaderCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String? subtitle;
  final Color? borderColor;
  final Color? iconBackgroundColor;
  final Color? iconColor;
  final TextStyle? titleStyle;
  final TextStyle? valueStyle;
  final TextStyle? subtitleStyle;

  const ReportHeaderCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.subtitle,
    this.borderColor,
    this.iconBackgroundColor,
    this.iconColor,
    this.titleStyle,
    this.valueStyle,
    this.subtitleStyle,
  });

  @override
  Widget build(BuildContext context) {
    final Color accent = iconBackgroundColor ?? borderColor ?? color.primaryColor;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: AppDecorations.card(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: iconBackgroundColor == null ? AppGradients.primary : null,
              color: iconBackgroundColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: iconColor ?? Colors.white, size: 24),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: titleStyle ?? AppTextStyles.label),
                const SizedBox(height: AppSpacing.xs),
                Text(value, style: valueStyle ?? AppTextStyles.headline),
                if (subtitle != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(subtitle!, style: subtitleStyle ?? AppTextStyles.caption),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
