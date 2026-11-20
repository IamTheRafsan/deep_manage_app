import 'package:deep_manage_app/Bloc/Subscription/SubscriptionCubit.dart';
import 'package:deep_manage_app/Model/Subscription/SubscriptionStatusModel.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:deep_manage_app/View/Subscription/SubscriptionScreen.dart';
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
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: color.primaryColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_rounded, color: Colors.white, size: 11),
                  SizedBox(width: 3),
                  Text(
                    'প্রফেশনাল',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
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
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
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
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  children: [
                    // Icon
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: color.primaryColor,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: color.primaryColor.withOpacity(0.30),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.workspace_premium_rounded,
                          color: Colors.white, size: 36),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      'প্রফেশনাল সংস্করণ প্রয়োজন',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: color.textPrimaryColor,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 8),

                    _buildStatusMessage(sub),

                    const SizedBox(height: 20),

                    // Plan card
                    _buildPlanCard(sub),

                    const SizedBox(height: 20),

                    // CTA Button
                    _buildCtaButton(context, sub),

                    const SizedBox(height: 8),

                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'এখন নয়',
                        style: TextStyle(color: color.neutralColor),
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

  Widget _buildStatusMessage(SubscriptionStatusModel sub) {
    String message;
    Color msgColor;

    if (sub.status == SubscriptionStatus.pending) {
      message =
          'আপনার পেমেন্ট যাচাইয়ের অনুরোধ পর্যালোচনাধীন আছে। অনুমোদনের পরে প্রিমিয়াম ফিচার চালু হবে।';
      msgColor = color.infoColor;
    } else if (sub.status == SubscriptionStatus.rejected) {
      if (sub.isInCooldown) {
        message =
            'আপনার অনুরোধ বাতিল করা হয়েছে। ${sub.cooldownDaysLeft} দিন পর আবার আবেদন করতে পারবেন।';
      } else {
        message = 'আপনার আগের অনুরোধ বাতিল হয়েছিল। নতুন পেমেন্ট করে আবেদন করুন।';
      }
      msgColor = color.warningColor;
    } else if (sub.status == SubscriptionStatus.expired) {
      message =
          'আপনার প্রফেশনাল সাবস্ক্রিপশনের মেয়াদ শেষ হয়েছে।${sub.isInCooldown ? ' ${sub.cooldownDaysLeft} দিন পর আবার আবেদন করতে পারবেন।' : ' নতুন পেমেন্ট করে নবায়ন করুন।'}';
      msgColor = color.warningColor;
    } else {
      message =
          'এই ফিচারটি শুধুমাত্র প্রফেশনাল প্ল্যানে পাওয়া যায়। মাসিক মাত্র ৳${sub.pricePerMonth} টাকায় সীমাহীন অ্যাক্সেস পান।';
      msgColor = color.textSecondaryColor;
    }

    return Text(
      message,
      style: TextStyle(fontSize: 13.5, color: msgColor, height: 1.5),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildPlanCard(SubscriptionStatusModel sub) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.primaryColor.withOpacity(0.25), width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  'প্রফেশনাল / Professional',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: color.primaryColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '৳${sub.pricePerMonth}/মাস',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    color: color.primaryColor,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._premiumFeatures().map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.check_circle_rounded,
                          color: color.successColor, size: 16),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        f,
                        style: const TextStyle(
                            fontSize: 13, color: color.textPrimaryColor),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildCtaButton(BuildContext context, SubscriptionStatusModel sub) {
    // Pending — no action
    if (sub.status == SubscriptionStatus.pending) {
      return const SizedBox.shrink();
    }

    // Cooldown — disabled button
    if (sub.isInCooldown) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey.shade300,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          child: Text(
            '${sub.cooldownDaysLeft} দিন পরে আবেদন করুন',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      );
    }

    // Normal CTA
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          Navigator.pop(context);
          _navigateToSubscriptionScreen(context);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: color.primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 3,
          shadowColor: color.primaryColor.withOpacity(0.35),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.workspace_premium_rounded, size: 18),
            SizedBox(width: 8),
            Text(
              'এখনই আপগ্রেড করুন',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _premiumFeatures() => [
        'সকল রিপোর্ট (বিক্রয়, ক্রয়, লাভ-লোকসান, স্টক)',
        'ব্যবহারকারী ও রোল ব্যবস্থাপনা',
        'মাল্টি আউটলেট ব্যবস্থাপনা',
        'স্টক ট্রান্সফার (গুদামের মধ্যে)',
        'কম স্টক নোটিফিকেশন',
        'অডিট লগ ও কার্যক্রমের ইতিহাস',
        'কুপন ও ছাড় ব্যবস্থাপনা',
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
