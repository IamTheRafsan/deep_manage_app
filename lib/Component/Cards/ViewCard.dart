import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Styles/Color.dart';

/// List-item card used by the list ("view") screens.
///
/// Soft white card: tinted icon circle, title, subtitle, optional date row.
class ViewCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final String? dateText;
  final VoidCallback onTap;

  const ViewCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.iconColor = color.primaryColor,
    this.backgroundColor = color.surface,
    this.dateText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardAll,
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: backgroundColor,
        borderRadius: AppRadius.cardAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(context),
                if (dateText != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  const Divider(height: 1),
                  const SizedBox(height: AppSpacing.md),
                  _datesRow(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: AppDecorations.iconCircle(iconColor.withValues(alpha: 0.12)),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: AppTextStyles.title,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: color.textHint),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTextStyles.body.copyWith(color: color.textMuted),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _datesRow() {
    return Row(
      children: [
        const Icon(Icons.calendar_today_outlined, size: 15, color: color.textHint),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            dateText!,
            style: AppTextStyles.caption,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
