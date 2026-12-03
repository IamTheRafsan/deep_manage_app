import 'package:flutter/material.dart';
import '../../Styles/AppText.dart';
import '../../Styles/AppTokens.dart';
import '../../Styles/Color.dart';

/// Label/value tile used on detail screens.
///
/// Soft tinted panel with the icon in a tinted circle. All parameters keep
/// their original meaning; [borderColor] is accepted for compatibility.
class InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? iconColor;
  final TextStyle? titleStyle;
  final TextStyle? valueStyle;
  final String? subTitle;
  final Color? valueColor;

  const InfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.subTitle,
    this.backgroundColor,
    this.borderColor,
    this.iconColor,
    this.titleStyle,
    this.valueStyle,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final Color tint = iconColor ?? color.primaryColor;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: backgroundColor ?? color.inputFill,
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: AppDecorations.iconCircle(tint.withValues(alpha: 0.12)),
            child: Icon(icon, color: tint, size: 18),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: titleStyle ?? AppTextStyles.label),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: valueStyle ??
                      AppTextStyles.titleSmall.copyWith(
                        color: valueColor ?? color.textDark,
                      ),
                ),
                if (subTitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subTitle!, style: AppTextStyles.caption),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
