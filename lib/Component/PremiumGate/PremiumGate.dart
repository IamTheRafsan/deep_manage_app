import 'package:deep_manage_app/Bloc/Subscription/SubscriptionCubit.dart';
import 'package:deep_manage_app/Component/Buttons/AppButton.dart';
import 'package:deep_manage_app/Model/Subscription/SubscriptionStatusModel.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:deep_manage_app/View/Subscription/SubscriptionScreen.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Wraps any widget or screen with premium access gating.
///
/// Usage — wrap a menu tile's onTap:
/// ```dart
/// PremiumGate.guard(context, child: () => ReportsScreen());
/// ```
///
/// Or wrap a widget directly to show a lock overlay:
/// ```dart
/// PremiumGate(child: ReportsMenuTile())
/// ```
class PremiumGate extends StatelessWidget {
  /// The child widget to display (with optional lock overlay).
  final Widget child;

  /// If true, the child is shown normally for professional users.
  /// If false, a lock icon is overlaid and taps open the paywall dialog.
  const PremiumGate({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SubscriptionCubit, SubscriptionStatusModel>(
      builder: (context, sub) {
        if (sub.isProfessional) return child;
        return _LockedOverlay(child: child);
      },
    );
  }

  /// Navigates to [screen] only if subscription is PROFESSIONAL.
  /// Otherwise shows the paywall bottom sheet.
  /// Use this in onTap handlers.
  static void guard(
    BuildContext context, {
    required Widget Function() screen,
  }) {
    final sub = context.read<SubscriptionCubit>().state;
    if (sub.isProfessional) {
      Navigator.push(context, AppPageRoute(builder: (_) => screen()));
    } else {
      _showPaywallSheet(context);
    }
  }

  /// Shows the paywall explanation bottom sheet.
  static void showPaywall(BuildContext context) => _showPaywallSheet(context);
}

// ── Lock overlay ──────────────────────────────────────────────────────────────

class _LockedOverlay extends StatelessWidget {
  final Widget child;
  const _LockedOverlay({required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => PremiumGate.showPaywall(context),
      behavior: HitTestBehavior.opaque,
      child: Stack(
        children: [
          IgnorePointer(child: Opacity(opacity: 0.45, child: child)),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                gradient: AppGradients.primary,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_rounded, color: Colors.white, size: 11),
                  const SizedBox(width: 3),
                  Text(
                    AppLocalizations.of(context).paywallBadge,
                    style: AppTextStyles.overline.copyWith(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Paywall bottom sheet ──────────────────────────────────────────────────────

void _showPaywallSheet(BuildContext context) {
  final sub = context.read<SubscriptionCubit>().state;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider.value(
      value: context.read<SubscriptionCubit>(),
      child: _PaywallSheet(sub: sub),
    ),
  );
}

class _PaywallSheet extends StatelessWidget {
  final SubscriptionStatusModel sub;
  const _PaywallSheet({required this.sub});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.surface,
        borderRadius: AppRadius.sheetAll,
        boxShadow: [
          BoxShadow(
            color: color.primaryColor.withValues(alpha: 0.12),
            blurRadius: 30,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.90,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                margin: const EdgeInsets.only(top: 10, bottom: 4),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: color.inputBorder,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.xxl),
                child: Column(
                  children: [
                    // Icon
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        gradient: AppGradients.primary,
                        borderRadius: AppRadius.cardAll,
                        boxShadow: AppShadows.button,
                      ),
                      child: const Icon(Icons.workspace_premium_rounded,
                          color: Colors.white, size: 36),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    Text(
                      l10n.paywallTitle,
                      style: AppTextStyles.headline,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: AppSpacing.sm),

                    _buildStatusMessage(l10n, sub),

                    const SizedBox(height: AppSpacing.xl),

                    // Plan card
                    _buildPlanCard(l10n, sub),

                    const SizedBox(height: AppSpacing.xl),

                    // CTA Button
                    _buildCtaButton(context, l10n, sub),

                    const SizedBox(height: AppSpacing.sm),

                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        l10n.paywallNotNow,
                        style: AppTextStyles.titleSmall
                            .copyWith(color: color.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusMessage(AppLocalizations l10n, SubscriptionStatusModel sub) {
    String message;
    Color msgColor;

    if (sub.status == SubscriptionStatus.pending) {
      message = l10n.paywallPending;
      msgColor = color.infoColor;
    } else if (sub.status == SubscriptionStatus.rejected) {
      if (sub.isInCooldown) {
        message =
            '${l10n.paywallRequestRejected} ${l10n.paywallApplyAgainAfter(sub.cooldownDaysLeft)}';
      } else {
        message = l10n.paywallPreviousRejected;
      }
      msgColor = color.warningColor;
    } else if (sub.status == SubscriptionStatus.expired) {
      message =
          '${l10n.paywallExpired} ${sub.isInCooldown ? l10n.paywallApplyAgainAfter(sub.cooldownDaysLeft) : l10n.paywallRenew}';
      msgColor = color.warningColor;
    } else {
      message = l10n.paywallDefaultMessage(sub.pricePerMonth);
      msgColor = color.textMuted;
    }

    return Text(
      message,
      style: AppTextStyles.body.copyWith(color: msgColor, height: 1.5),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildPlanCard(AppLocalizations l10n, SubscriptionStatusModel sub) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: color.primaryTint.withValues(alpha: 0.6),
        borderRadius: AppRadius.cardAll,
        border: Border.all(color: color.primaryColor.withValues(alpha: 0.18)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  l10n.paywallPlanName,
                  style: AppTextStyles.title.copyWith(
                    fontWeight: FontWeight.w700,
                    color: color.primaryColor,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  l10n.paywallPricePerMonth(sub.pricePerMonth),
                  style: AppTextStyles.titleLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    color: color.primaryColor,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ..._premiumFeatures(l10n).map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.check_circle_rounded,
                          color: color.success, size: 16),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(f, style: AppTextStyles.body),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildCtaButton(
      BuildContext context, AppLocalizations l10n, SubscriptionStatusModel sub) {
    // Pending — no action
    if (sub.status == SubscriptionStatus.pending) {
      return const SizedBox.shrink();
    }

    // Cooldown — disabled button
    if (sub.isInCooldown) {
      return AppButton(
        variant: AppButtonVariant.secondary,
        text: l10n.paywallApplyAfterDays(sub.cooldownDaysLeft),
        onPressed: null,
        enabled: false,
        textColor: color.textMuted,
      );
    }

    // Normal CTA
    return AppButton(
      variant: AppButtonVariant.primary,
      text: l10n.paywallUpgradeNow,
      icon: Icons.workspace_premium_rounded,
      onPressed: () {
        Navigator.pop(context);
        _navigateToSubscriptionScreen(context);
      },
    );
  }

  List<String> _premiumFeatures(AppLocalizations l10n) => [
        l10n.paywallFeatureReports,
        l10n.paywallFeatureUsersRoles,
        l10n.paywallFeatureMultiOutlet,
        l10n.paywallFeatureStockTransfer,
        l10n.paywallFeatureLowStock,
        l10n.paywallFeatureAuditLog,
        l10n.paywallFeatureCoupons,
      ];
}

void _navigateToSubscriptionScreen(BuildContext context) {
  Navigator.push(
    context,
    AppPageRoute(
      builder: (_) => BlocProvider.value(
        value: context.read<SubscriptionCubit>(),
        child: const SubscriptionScreen(),
      ),
    ),
  );
}
