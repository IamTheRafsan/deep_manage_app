import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:flutter/material.dart';

import '../../Styles/Color.dart';

/// Tappable settings-style row (Profile / Configuration screens).
///
/// Icon sits in a soft tinted circle. Text is dark for the default teal rows;
/// rows given a different [iconColor] (e.g. red for destructive actions) use
/// that colour for the text too, as before.
class ProfileScreenCard extends StatelessWidget {
  final IconData? icon;
  final String header;
  final VoidCallback? onTap;
  final Color iconColor;
  /// Replaces the chevron (e.g. an inline switch). Defaults to a chevron.
  final Widget? trailing;

  const ProfileScreenCard({super.key,
  required this.icon,
    required this.header,
    required this.onTap,
    this.iconColor = color.primaryColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDefaultTint = iconColor == color.primaryColor;
    final Color textColor = isDefaultTint ? color.textDark : iconColor;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardAll,
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: color.surface,
        borderRadius: AppRadius.cardAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: AppDecorations.iconCircle(iconColor.withValues(alpha: 0.12)),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    header,
                    style: AppTextStyles.titleSmall.copyWith(color: textColor),
                  ),
                ),
                trailing ??
                    Icon(
                      Icons.chevron_right_rounded,
                      color: isDefaultTint ? color.textHint : iconColor,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
