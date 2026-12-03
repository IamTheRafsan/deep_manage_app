import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../Model/RoleModel/RoleModel.dart';
import '../../Styles/AppText.dart';
import '../../Styles/AppTokens.dart';
import '../../Styles/Color.dart';

class RoleCard extends StatelessWidget {
  final RoleModel role;
  final VoidCallback onTap;

  const RoleCard({
    super.key,
    required this.role,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.cardGap),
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
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(context),
                const SizedBox(height: AppSpacing.md),
                const Divider(height: 1),
                const SizedBox(height: AppSpacing.md),
                _permissionPreview(context),
                const SizedBox(height: AppSpacing.md),
                _datesRow(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final Color tint = role.systemRole ? color.warning : color.primaryColor;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: AppDecorations.iconCircle(
              role.systemRole ? color.warningTint : color.primaryTint),
          child: Icon(
            role.systemRole ? Icons.lock_outline_rounded : Icons.badge_outlined,
            color: tint,
            size: 22,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text(role.name, style: AppTextStyles.title),
              if (role.systemRole)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.warningTint,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    AppLocalizations.of(context).roleSystemBadge,
                    style: AppTextStyles.label.copyWith(
                      color: color.warningText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: color.textHint),
      ],
    );
  }

  Widget _permissionPreview(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.security_outlined, size: 18, color: color.textMuted),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).permissions,
                style: AppTextStyles.label,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                role.permission.join(", "),
                style: AppTextStyles.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _datesRow(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              const Icon(Icons.calendar_today_outlined,
                  size: 16, color: color.textHint),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  role.created_date ?? l10n.notSet,
                  style: AppTextStyles.caption,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        if ((role.updated_date?.isNotEmpty ?? false) &&
            role.updated_date != role.created_date)
          Expanded(
            child: Row(
              children: [
                const Icon(Icons.update_outlined,
                    size: 16, color: color.textHint),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l10n.roleUpdatedOn(role.updated_date!),
                    style: AppTextStyles.caption,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
