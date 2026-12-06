import 'package:flutter/material.dart';

import '../../Service/ConnectivityService.dart';
import '../../Service/OfflineSyncService.dart';
import '../../Styles/AppText.dart';
import '../../Styles/AppTokens.dart';
import '../../Styles/Color.dart';
import '../../Utility/AppPageRoute.dart';
import '../../Utility/NumberFormatter.dart';
import '../../View/Offline/PendingSalesScreen.dart';
import '../../l10n/app_localizations.dart';

/// Picks the singular or plural string and shows the number in the app's
/// language (১, ২ … in Bangla).
String offlineCount(
  BuildContext context,
  int count,
  String Function(Object count) one,
  String Function(Object count) many,
) {
  final n = NumberFormatter.quantity(count, context: context);
  return count == 1 ? one(n) : many(n);
}

/// Slim status strip shown above the page content:
///
/// * offline: sales will be kept on this phone;
/// * syncing: offline sales are being sent;
/// * some sales need the user (failed / check needed);
/// * online with sales still waiting.
///
/// Hidden when online with nothing queued. Tapping it opens Offline sales.
class OfflineStatusBanner extends StatelessWidget {
  const OfflineStatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: ConnectivityService.onConnectivityChanged,
      initialData: ConnectivityService.isCurrentlyOnline,
      builder: (context, snapshot) {
        final online = snapshot.data ?? true;
        return ValueListenableBuilder<OfflineSyncStatus>(
          valueListenable: OfflineSyncService.status,
          builder: (context, status, _) {
            return AnimatedSize(
              duration: AppMotion.surfaceEnter,
              curve: AppMotion.enterCurve,
              alignment: Alignment.topCenter,
              child: _build(context, online, status) ??
                  const SizedBox(width: double.infinity),
            );
          },
        );
      },
    );
  }

  Widget? _build(BuildContext context, bool online, OfflineSyncStatus s) {
    final l = AppLocalizations.of(context);

    if (!online) {
      return _Strip(
        tint: color.warningTint,
        foreground: color.warningText,
        icon: Icons.cloud_off_rounded,
        title: l.offlineBannerTitle,
        subtitle: s.isEmpty
            ? l.offlineBannerHint
            : offlineCount(context, s.total, l.offlineBannerSavedOne, l.offlineBannerSaved),
        onTap: s.isEmpty ? null : () => _openPending(context),
      );
    }

    if (s.syncing) {
      return _Strip(
        tint: color.infoTint,
        foreground: color.info,
        busy: true,
        title: offlineCount(context, s.pending, l.offlineSyncingOne, l.offlineSyncing),
        onTap: () => _openPending(context),
      );
    }

    if (s.needsAttention > 0) {
      return _Strip(
        tint: color.dangerTint,
        foreground: color.dangerText,
        icon: Icons.error_outline_rounded,
        title: offlineCount(context, s.needsAttention, l.offlineNeedAttentionOne, l.offlineNeedAttention),
        subtitle: s.pending > 0
            ? offlineCount(context, s.pending, l.offlineWaitingOne, l.offlineWaiting)
            : null,
        actionLabel: l.offlineReview,
        onAction: () => _openPending(context),
        onTap: () => _openPending(context),
      );
    }

    if (s.pending > 0) {
      return _Strip(
        tint: color.infoTint,
        foreground: color.info,
        icon: Icons.cloud_upload_outlined,
        title: offlineCount(context, s.pending, l.offlineWaitingOne, l.offlineWaiting),
        actionLabel: l.offlineSyncNow,
        onAction: OfflineSyncService.syncNow,
        onTap: () => _openPending(context),
      );
    }

    return null;
  }

  static void _openPending(BuildContext context) {
    Navigator.push(context, AppPageRoute(builder: (_) => const PendingSalesScreen()));
  }
}

class _Strip extends StatelessWidget {
  final Color tint;
  final Color foreground;
  final IconData? icon;
  final bool busy;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onTap;

  const _Strip({
    required this.tint,
    required this.foreground,
    this.icon,
    this.busy = false,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
      child: Material(
        color: tint,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: AppDecorations.iconCircle(color.surface.withValues(alpha: 0.7)),
                  child: busy
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
                        )
                      : Icon(icon, size: 18, color: foreground),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: AppTextStyles.titleSmall.copyWith(color: foreground)),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: AppTextStyles.caption.copyWith(color: color.textDark.withValues(alpha: 0.75)),
                        ),
                      ],
                    ],
                  ),
                ),
                if (actionLabel != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  TextButton(
                    onPressed: onAction,
                    style: TextButton.styleFrom(
                      foregroundColor: foreground,
                      backgroundColor: color.surface.withValues(alpha: 0.7),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      minimumSize: const Size(0, 34),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(borderRadius: AppRadius.controlAll),
                      textStyle: AppTextStyles.label.copyWith(fontWeight: FontWeight.w600),
                    ),
                    child: Text(actionLabel!),
                  ),
                ] else if (onTap != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Icon(Icons.chevron_right_rounded, color: foreground),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
