import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../Component/Buttons/AppButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Offline/OfflineStatusBanner.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Model/Offline/PendingSaleModel.dart';
import '../../Service/ConnectivityService.dart';
import '../../Service/OfflineDatabaseService.dart';
import '../../Service/OfflineSyncService.dart';
import '../../Styles/AppText.dart';
import '../../Styles/AppTokens.dart';
import '../../Styles/Color.dart';
import '../../Utility/ConfirmDialog.dart';
import '../../Utility/NumberFormatter.dart';
import '../../l10n/app_localizations.dart';

/// Sales saved on this phone that have not reached the server yet, with what
/// the user can do about each: wait, retry, send anyway or delete.
class PendingSalesScreen extends StatefulWidget {
  const PendingSalesScreen({super.key});

  @override
  State<PendingSalesScreen> createState() => _PendingSalesScreenState();
}

class _PendingSalesScreenState extends State<PendingSalesScreen> {
  List<PendingSaleModel> _sales = [];
  bool _loaded = false;
  bool _online = ConnectivityService.isCurrentlyOnline;
  StreamSubscription<bool>? _connectivitySub;
  StreamSubscription<int>? _syncedSub;

  @override
  void initState() {
    super.initState();
    OfflineSyncService.status.addListener(_reload);
    _connectivitySub = ConnectivityService.onConnectivityChanged.listen((online) {
      if (mounted) setState(() => _online = online);
    });
    _syncedSub = OfflineSyncService.onSalesSynced.listen((_) {
      if (!mounted) return;
      SuccessSnackBar.show(context, message: AppLocalizations.of(context).offlineSalesSynced);
    });
    _reload();
  }

  @override
  void dispose() {
    OfflineSyncService.status.removeListener(_reload);
    _connectivitySub?.cancel();
    _syncedSub?.cancel();
    super.dispose();
  }

  Future<void> _reload() async {
    final sales = await OfflineDatabaseService.pendingSalesForCurrentShop();
    if (!mounted) return;
    setState(() {
      _sales = sales;
      _loaded = true;
    });
  }

  Future<void> _delete(PendingSaleModel sale) async {
    final l = AppLocalizations.of(context);
    final confirmed = await ConfirmDialog.show(
      context,
      title: l.offlineDeleteTitle,
      message: l.offlineDeleteBody,
    );
    if (!confirmed || !mounted) return;
    await OfflineSyncService.delete(sale);
    if (mounted) SuccessSnackBar.show(context, message: l.offlineSaleDeleted);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GlobalScaffold(
      title: l.offlineSalesTitle,
      allowOffline: true,
      showOfflineStatus: false,
      body: ValueListenableBuilder<OfflineSyncStatus>(
        valueListenable: OfflineSyncService.status,
        builder: (context, status, _) {
          if (!_loaded) {
            return const Center(child: CircularProgressIndicator(color: color.primaryColor));
          }
          return RefreshIndicator(
            color: color.primaryColor,
            onRefresh: () async {
              await ConnectivityService.checkConnectivity();
              await OfflineSyncService.syncNow();
              await _reload();
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.section),
              children: _sales.isEmpty
                  ? [_EmptyState(online: _online)]
                  : [
                      _SummaryCard(status: status, online: _online),
                      const SizedBox(height: AppSpacing.lg),
                      for (final sale in _sales)
                        _PendingSaleCard(
                          sale: sale,
                          busy: status.syncing,
                          online: _online,
                          onRetry: () => OfflineSyncService.retry(sale),
                          onSendAnyway: () => OfflineSyncService.sendAnyway(sale),
                          onDelete: () => _delete(sale),
                        ),
                    ],
            ),
          );
        },
      ),
    );
  }
}

// ─── Summary ─────────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final OfflineSyncStatus status;
  final bool online;

  const _SummaryCard({required this.status, required this.online});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final accent = online ? color.primaryColor : color.warning;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: AppDecorations.iconCircle(accent.withValues(alpha: 0.12)),
                child: Icon(
                  online ? Icons.cloud_upload_outlined : Icons.cloud_off_rounded,
                  color: accent,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(online ? l.offlineSummaryTitle : l.offlineBannerTitle,
                        style: AppTextStyles.title),
                    const SizedBox(height: 2),
                    Text(
                      online ? l.offlineSummaryOnlineHint : l.offlineBannerHint,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  value: status.pending,
                  label: l.offlineStatusWaiting,
                  tint: color.infoTint,
                  foreground: color.info,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatTile(
                  value: status.failed,
                  label: l.offlineStatusFailed,
                  tint: color.dangerTint,
                  foreground: color.dangerText,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatTile(
                  value: status.review,
                  label: l.offlineStatusReview,
                  tint: color.warningTint,
                  foreground: color.warningText,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            text: status.syncing
                ? offlineCount(context, status.pending, l.offlineSyncingOne, l.offlineSyncing)
                : l.offlineSyncNow,
            icon: Icons.sync_rounded,
            variant: AppButtonVariant.primary,
            isLoading: status.syncing,
            enabled: online && status.pending > 0,
            onPressed: OfflineSyncService.syncNow,
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final int value;
  final String label;
  final Color tint;
  final Color foreground;

  const _StatTile({
    required this.value,
    required this.label,
    required this.tint,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final active = value > 0;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: active ? tint : color.inputFill,
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: Column(
        children: [
          Text(
            NumberFormatter.quantity(value, context: context),
            style: AppTextStyles.titleLarge.copyWith(
              color: active ? foreground : color.textHint,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.label.copyWith(color: active ? foreground : color.textMuted),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ─── One sale ────────────────────────────────────────────────────────────────

class _PendingSaleCard extends StatelessWidget {
  final PendingSaleModel sale;
  final bool busy;
  final bool online;
  final VoidCallback onRetry;
  final VoidCallback onSendAnyway;
  final VoidCallback onDelete;

  const _PendingSaleCard({
    required this.sale,
    required this.busy,
    required this.online,
    required this.onRetry,
    required this.onSendAnyway,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final when = DateFormat('dd MMM yyyy, hh:mm a').format(sale.createdAt);
    final outlet = sale.outletName;
    final failed = sale.status == PendingSaleStatus.failed;
    final review = sale.status == PendingSaleStatus.review;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sale.reference.isEmpty ? '—' : sale.reference,
                      style: AppTextStyles.title,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      outlet == null ? when : '$when  ·  $outlet',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _StatusChip(status: sale.status),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: color.divider),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              const Icon(Icons.person_outline_rounded, size: 18, color: color.textMuted),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  sale.customerName ?? l.walkInCustomer,
                  style: AppTextStyles.body,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                NumberFormatter.money(sale.total, context: context),
                style: AppTextStyles.title.copyWith(color: color.primaryColor),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              const Icon(Icons.shopping_bag_outlined, size: 18, color: color.textMuted),
              const SizedBox(width: AppSpacing.sm),
              Text(
                offlineCount(context, sale.itemCount, l.offlineItemsOne, l.offlineItems),
                style: AppTextStyles.caption,
              ),
            ],
          ),
          if (failed || review) ...[
            const SizedBox(height: AppSpacing.md),
            _MessageBox(
              tint: failed ? color.dangerTint : color.warningTint,
              foreground: failed ? color.dangerText : color.warningText,
              icon: failed ? Icons.error_outline_rounded : Icons.help_outline_rounded,
              message: failed
                  ? (sale.lastError?.trim().isNotEmpty == true
                      ? sale.lastError!.trim()
                      : l.offlineFailedFallback)
                  : l.offlineReviewExplain,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _ActionButton(
                label: l.delete,
                icon: Icons.delete_outline_rounded,
                foreground: color.danger,
                onPressed: busy ? null : onDelete,
              ),
              if (failed) ...[
                const SizedBox(width: AppSpacing.sm),
                _ActionButton(
                  label: l.retry,
                  icon: Icons.refresh_rounded,
                  foreground: color.primaryColor,
                  filled: true,
                  onPressed: busy || !online ? null : onRetry,
                ),
              ],
              if (review) ...[
                const SizedBox(width: AppSpacing.sm),
                _ActionButton(
                  label: l.offlineSendAnyway,
                  icon: Icons.send_rounded,
                  foreground: color.primaryColor,
                  filled: true,
                  onPressed: busy || !online ? null : onSendAnyway,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final PendingSaleStatus status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (String label, Color tint, Color foreground) = switch (status) {
      PendingSaleStatus.pending => (l.offlineStatusWaiting, color.infoTint, color.info),
      PendingSaleStatus.failed => (l.offlineStatusFailed, color.dangerTint, color.dangerText),
      PendingSaleStatus.review => (l.offlineStatusReview, color.warningTint, color.warningText),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(label, style: AppTextStyles.label.copyWith(color: foreground, fontWeight: FontWeight.w600)),
    );
  }
}

class _MessageBox extends StatelessWidget {
  final Color tint;
  final Color foreground;
  final IconData icon;
  final String message;

  const _MessageBox({
    required this.tint,
    required this.foreground,
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(message, style: AppTextStyles.caption.copyWith(color: foreground)),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color foreground;
  final bool filled;
  final VoidCallback? onPressed;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.foreground,
    this.filled = false,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : foreground;
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: fg,
        backgroundColor: filled ? foreground : foreground.withValues(alpha: 0.08),
        disabledForegroundColor: filled ? Colors.white.withValues(alpha: 0.8) : color.textHint,
        disabledBackgroundColor: filled ? foreground.withValues(alpha: 0.4) : color.inputFill,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        minimumSize: const Size(0, 40),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.controlAll),
        textStyle: AppTextStyles.label.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ─── Empty ───────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final bool online;

  const _EmptyState({required this.online});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.section * 2),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: AppDecorations.iconCircle(color.successTint),
            child: const Icon(Icons.cloud_done_outlined, size: 34, color: color.success),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l.offlineEmptyTitle, style: AppTextStyles.title, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Text(
              online ? l.offlineEmptyHint : l.offlineBannerHint,
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
