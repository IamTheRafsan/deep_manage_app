import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../Sale/AddSaleScreen.dart';
import '../Sale/ViewSaleScreen.dart';
import '../Purchase/AddPurchaseScreen.dart';
import '../Purchase/ViewPurchaseScreen.dart';
import '../Product/AddProductScreen.dart';
import '../Product/ViewProductScreen.dart';
import '../ProductCategory/AddProductCategoryScreen.dart';
import '../ProductCategory/ViewProductCategoryScreen.dart';
import '../Brand/AddBrandScreen.dart';
import '../Brand/ViewBrandScreen.dart';
import '../POS/PosScreen.dart';

import '../../Bloc/HomeScreen/HomeScreenBloc.dart';
import '../../Bloc/HomeScreen/HomeScreenEvent.dart';
import '../../Bloc/HomeScreen/HomeScreenState.dart';
import '../../Model/Dashboard/DashboardModel.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Service/ConnectivityService.dart';
import '../../Service/LocalNotificationService.dart';
import '../../Styles/AppText.dart';
import '../../Styles/Color.dart';
import '../../Utility/NumberFormatter.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import '../NoInternet/NoInternetScreen.dart';

const Color _kPageBackground = Color(0xFFF4F6F8);
const Color _kCardBorder = Color(0x14000000);

/// Upper bound applied to the OS font-scale setting. The dashboard is a
/// density-driven layout: past ~1.3 the numbers stop fitting their cards no
/// matter how the boxes are sized, so we cap the scale rather than overflow.
const double _kMaxTextScale = 1.3;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _dismissedForSession = false;
  bool _showAllActions = false;

  @override
  void initState() {
    super.initState();
    context.read<HomeScreenBloc>().add(const LoadHomeDashboard());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      LocalNotificationService.requestPermission().then((_) {
        LocalNotificationService.scheduleDailySummary();
      });
    });
  }

  void _showDismissSetupDialog() {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.dismissSetupGuideTitle),
        content: Text(l10n.dismissSetupGuideMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.noKeep),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: color.primaryColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _dismissedForSession = true;
              });
            },
            child: Text(l10n.yesDismiss),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // LAYOUT METRICS
  // ===========================================================================

  /// Effective text scale after clamping, used to size fixed-height boxes so
  /// they grow with the user's font setting instead of overflowing.
  double get _textScale =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: _kMaxTextScale).scale(1.0);

  double get _horizontalPadding => ResponsiveLayout.isMobile(context) ? 16 : 24;

  double get _chartHeight => ResponsiveLayout.isMobile(context) ? 200 : 240;

  bool get _isWide =>
      ResponsiveLayout.isDesktop(context) || ResponsiveLayout.isTablet(context);

  BoxDecoration get _cardDecoration => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kCardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      );

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      showBackButton: false,
      titleWidget: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppLocalizations.of(context).businessDashboard,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.15,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1),
          Text(
            _getFormattedDate(),
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 11,
              fontWeight: FontWeight.w400,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      body: MediaQuery(
        // Clamp once at the top so every descendant inherits the bounded scale.
        data: MediaQuery.of(context).copyWith(
          textScaler:
              MediaQuery.textScalerOf(context).clamp(maxScaleFactor: _kMaxTextScale),
        ),
        child: ColoredBox(
          color: _kPageBackground,
          child: BlocBuilder<HomeScreenBloc, HomeScreenState>(
            builder: (context, state) {
              if (state is HomeLoading) {
                return const Center(child: CustomCircularIndicator());
              }

              if (state is HomeError) {
                return _buildErrorState(state.message);
              }

              if (state is HomeLoaded) {
                return _buildDashboard(state.data);
              }

              return Center(
                child: Text(AppLocalizations.of(context).noDataAvailable),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard(HomeDashboardData data) {
    return RefreshIndicator(
      color: color.primaryColor,
      onRefresh: () async {
        context.read<HomeScreenBloc>().add(const LoadHomeDashboard());
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          _horizontalPadding,
          16,
          _horizontalPadding,
          // Clear the system gesture inset so the last card is never cut off.
          24 + MediaQuery.of(context).padding.bottom,
        ),
        child: Center(
          child: ConstrainedBox(
            // Stops cards stretching into unreadable bands on tablets/desktop.
            constraints: const BoxConstraints(maxWidth: 1400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImportantActionsCard(),
                if (data.setup != 1 && !_dismissedForSession) ...[
                  const SizedBox(height: 16),
                  _buildGettingStartedBanner(data),
                ],
                const SizedBox(height: 16),
                _buildStatsGrid(data),
                const SizedBox(height: 16),
                _buildPair(
                  first: _buildRevenueExpenseChart(data),
                  second: _buildSalesTrendChart(data),
                  firstFlex: 5,
                  secondFlex: 5,
                ),
                const SizedBox(height: 16),
                _buildPair(
                  first: _buildStockStatusCard(data),
                  second: _buildRecentActivitiesCard(data),
                  firstFlex: 4,
                  secondFlex: 6,
                ),
                const SizedBox(height: 16),
                _buildLowStockAlertsCard(data),
                const SizedBox(height: 16),
                _buildTopProductsCard(data),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Side-by-side on tablet/desktop, stacked on phones.
  Widget _buildPair({
    required Widget first,
    required Widget second,
    required int firstFlex,
    required int secondFlex,
  }) {
    if (_isWide) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: firstFlex, child: first),
            const SizedBox(width: 16),
            Expanded(flex: secondFlex, child: second),
          ],
        ),
      );
    }

    return Column(
      children: [
        first,
        const SizedBox(height: 16),
        second,
      ],
    );
  }

  // ===========================================================================
  // ERROR STATE
  // ===========================================================================

  Widget _buildErrorState(String message) {
    if (!ConnectivityService.isCurrentlyOnline ||
        ConnectivityService.isConnectionError(message)) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: NoInternetWidget(
            showLanguageToggle: true,
            onRetry: () async {
              context.read<HomeScreenBloc>().add(const LoadHomeDashboard());
            },
          ),
        ),
      );
    }

    // Scrollable so a long backend message can never overflow a short screen.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_off_rounded, size: 56, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppText.BodyText().copyWith(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  context.read<HomeScreenBloc>().add(const LoadHomeDashboard());
                },
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(AppLocalizations.of(context).retry),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color.primaryColor,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // DATE FORMATTER
  // ===========================================================================

  String _getFormattedDate() {
    final now = DateTime.now();
    try {
      final locale = Localizations.localeOf(context).languageCode;
      return DateFormat.yMMMMd(locale).format(now);
    } catch (_) {
      return "${now.day}/${now.month}/${now.year}";
    }
  }

  // ===========================================================================
  // GETTING STARTED SETUP GUIDE
  // ===========================================================================

  Widget _buildGettingStartedBanner(HomeDashboardData data) {
    if (data.setup == 1 || _dismissedForSession) {
      return const SizedBox.shrink();
    }

    final bool isCatDone = data.totalCategories > 0 || data.totalProducts > 0;
    final bool isBrDone = data.totalBrands > 0 || data.totalProducts > 0;
    final bool isProdDone = data.totalProducts > 0;
    final bool isPurchDone = data.recentPurchases.isNotEmpty;
    final bool isSlDone = data.salesCount > 0 || data.recentSales.isNotEmpty;

    final int completedCount = (isCatDone ? 1 : 0) +
        (isBrDone ? 1 : 0) +
        (isProdDone ? 1 : 0) +
        (isPurchDone ? 1 : 0) +
        (isSlDone ? 1 : 0);

    if (completedCount == 5) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);

    final steps = [
      _SetupStepItem(
        stepNumber: 1,
        title: l10n.setupStep1Title,
        subtitle: l10n.setupStep1Subtitle,
        icon: Icons.category_outlined,
        isDone: isCatDone,
        isActive: !isCatDone,
        isLocked: false,
        onTap: () {
          Navigator.push(
            context,
            AppPageRoute(builder: (_) => const AddProductCategoryScreen()),
          ).then((_) {
            if (mounted) {
              context.read<HomeScreenBloc>().add(const LoadHomeDashboard());
            }
          });
        },
      ),
      _SetupStepItem(
        stepNumber: 2,
        title: l10n.setupStep2Title,
        subtitle: l10n.setupStep2Subtitle,
        icon: Icons.branding_watermark_outlined,
        isDone: isBrDone,
        isActive: isCatDone && !isBrDone,
        isLocked: !isCatDone,
        onTap: () {
          Navigator.push(
            context,
            AppPageRoute(builder: (_) => const AddBrandScreen()),
          ).then((_) {
            if (mounted) {
              context.read<HomeScreenBloc>().add(const LoadHomeDashboard());
            }
          });
        },
      ),
      _SetupStepItem(
        stepNumber: 3,
        title: l10n.setupStep3Title,
        subtitle: l10n.setupStep3Subtitle,
        icon: Icons.inventory_2_outlined,
        isDone: isProdDone,
        isActive: isCatDone && isBrDone && !isProdDone,
        isLocked: !(isCatDone && isBrDone),
        onTap: () {
          Navigator.push(
            context,
            AppPageRoute(builder: (_) => const AddProductScreen()),
          ).then((_) {
            if (mounted) {
              context.read<HomeScreenBloc>().add(const LoadHomeDashboard());
            }
          });
        },
      ),
      _SetupStepItem(
        stepNumber: 4,
        title: l10n.setupStep4Title,
        subtitle: l10n.setupStep4Subtitle,
        icon: Icons.shopping_bag_outlined,
        isDone: isPurchDone,
        isActive: isCatDone && isBrDone && isProdDone && !isPurchDone,
        isLocked: !(isCatDone && isBrDone && isProdDone),
        onTap: () {
          Navigator.push(
            context,
            AppPageRoute(builder: (_) => const AddPurchaseScreen()),
          ).then((_) {
            if (mounted) {
              context.read<HomeScreenBloc>().add(const LoadHomeDashboard());
            }
          });
        },
      ),
      _SetupStepItem(
        stepNumber: 5,
        title: l10n.setupStep5Title,
        subtitle: l10n.setupStep5Subtitle,
        icon: Icons.point_of_sale_outlined,
        isDone: isSlDone,
        isActive: isCatDone && isBrDone && isProdDone && isPurchDone && !isSlDone,
        isLocked: !(isCatDone && isBrDone && isProdDone && isPurchDone),
        onTap: () {
          Navigator.push(
            context,
            AppPageRoute(builder: (_) => const PosScreen()),
          ).then((_) {
            if (mounted) {
              context.read<HomeScreenBloc>().add(const LoadHomeDashboard());
            }
          });
        },
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.primaryColor.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: color.primaryColor.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.rocket_launch_rounded, color: color.primaryColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.setupGuideTitle,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: color.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.setupGuideProgress(completedCount.toString()),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: color.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: _showDismissSetupDialog,
                icon: const Icon(Icons.close, size: 14, color: Colors.grey),
                label: Text(
                  l10n.dismiss,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: completedCount / 5,
              minHeight: 6,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(color.primaryColor),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 8),
          for (int i = 0; i < steps.length; i++) ...[
            _buildSetupStepTile(steps[i]),
            if (i < steps.length - 1) const SizedBox(height: 4),
          ],
        ],
      ),
    );
  }

  Widget _buildSetupStepTile(_SetupStepItem step) {
    final l10n = AppLocalizations.of(context);
    Widget leadingIcon;
    if (step.isDone) {
      leadingIcon = Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.green.shade200),
        ),
        child: Icon(Icons.check_rounded, color: Colors.green.shade700, size: 20),
      );
    } else if (step.isActive) {
      leadingIcon = Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color.primaryColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.primaryColor.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            '${step.stepNumber}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      );
    } else {
      leadingIcon = Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.lock_outline_rounded, color: Colors.grey.shade400, size: 18),
      );
    }

    return InkWell(
      onTap: step.isActive ? step.onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: step.isActive ? color.primaryColor.withOpacity(0.05) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: step.isActive
              ? Border.all(color: color.primaryColor.withOpacity(0.25))
              : null,
        ),
        child: Row(
          children: [
            leadingIcon,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    step.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: step.isActive ? FontWeight.bold : FontWeight.w600,
                      color: step.isDone
                          ? Colors.grey.shade600
                          : (step.isLocked ? Colors.grey.shade500 : color.textPrimaryColor),
                      decoration: step.isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    step.isDone
                        ? l10n.stepCompleted
                        : (step.isLocked ? l10n.completePreviousStepFirst : step.subtitle),
                    style: TextStyle(
                      fontSize: 12,
                      color: step.isDone
                          ? Colors.green.shade600
                          : (step.isLocked ? Colors.grey.shade400 : Colors.grey.shade600),
                      fontWeight: step.isDone ? FontWeight.w500 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            if (step.isActive) ...[
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: step.onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: color.primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(
                  l10n.startAction,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // STATS GRID
  // ===========================================================================

  Widget _buildStatsGrid(HomeDashboardData data) {
    final l10n = AppLocalizations.of(context);

    final stats = <_StatItem>[
      _StatItem(
        title: l10n.todaySSales,
        value: data.totalRevenue,
        change: l10n.today,
        changeColor: Colors.green.shade600,
        icon: Icons.trending_up_rounded,
        color: Colors.green.shade600,
      ),
      _StatItem(
        title: l10n.todaySExpenses,
        value: data.totalExpenses,
        change: l10n.today,
        changeColor: Colors.red.shade600,
        icon: Icons.trending_down_rounded,
        color: Colors.red.shade600,
      ),
      _StatItem(
        title: l10n.todaySProfit,
        value: data.todayProfit,
        change: l10n.today,
        changeColor:
            data.todayProfit >= 0 ? Colors.green.shade600 : Colors.red.shade600,
        icon: Icons.account_balance_wallet_rounded,
        color: Colors.blue.shade600,
      ),
      _StatItem(
        title: l10n.salesOrders,
        value: data.salesCount.toDouble(),
        change: l10n.today,
        changeColor: Colors.blueGrey,
        icon: Icons.shopping_cart_rounded,
        color: Colors.orange.shade700,
        isCurrency: false,
      ),
      _StatItem(
        title: l10n.monthlySales,
        value: data.monthlySales,
        change: l10n.thisMonth,
        changeColor: Colors.green.shade600,
        icon: Icons.auto_graph_rounded,
        color: Colors.teal.shade600,
      ),
      _StatItem(
        title: l10n.monthlyProfit,
        value: data.monthlyProfit,
        change: l10n.thisMonth,
        changeColor: data.monthlyProfit >= 0
            ? Colors.green.shade600
            : Colors.red.shade600,
        icon: Icons.monetization_on_rounded,
        color: Colors.indigo.shade500,
      ),
      _StatItem(
        title: l10n.salesDue,
        value: data.salesDue,
        change: l10n.outstanding,
        changeColor: Colors.orange.shade700,
        icon: Icons.pending_actions_rounded,
        color: Colors.deepOrange.shade400,
      ),
      _StatItem(
        title: l10n.purchaseDue,
        value: data.purchaseDue,
        change: l10n.toPay,
        changeColor: Colors.red.shade600,
        icon: Icons.payment_rounded,
        color: Colors.redAccent.shade200,
      ),
    ];

    // A fixed mainAxisExtent instead of childAspectRatio is the core overflow
    // fix here. With a ratio, card height is derived from the column width, so
    // a narrow phone yields a short card that its own contents don't fit. This
    // sizes the card from the content it actually has to hold.
    //
    //   padding 26 + icon row 34 + gap 10 + value 24 + gap 3 + title 15  ≈ 112
    //
    // ...then scaled by the (clamped) font setting, which is what actually
    // grows the three text lines.
    final double cardExtent = 112 + (34 * (_textScale - 1.0));

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      // maxCrossAxisExtent adapts the column count to any screen width on its
      // own: 2 columns on a 320dp phone, 6 on a desktop, no breakpoint table.
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 210,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: cardExtent,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) => _buildStatCard(stats[index]),
    );
  }

  Widget _buildStatCard(_StatItem stat) {
    final String display = stat.isCurrency
        ? NumberFormatter.compactMoney(stat.value)
        : NumberFormatter.quantity(stat.value);
    final String exact = stat.isCurrency
        ? NumberFormatter.money(stat.value)
        : NumberFormatter.quantity(stat.value);

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: stat.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(stat.icon, color: stat.color, size: 18),
              ),
              const Spacer(),
              // Flexible + ellipsis so the period chip yields to the icon
              // rather than overflowing the card on narrow columns.
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: stat.changeColor.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    stat.change,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      color: stat.changeColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          // Compact text still can't fit every value at every scale, so let it
          // shrink the last few pixels rather than clip.
          Tooltip(
            message: exact,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                display,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: color.textPrimaryColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            stat.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHARTS
  // ===========================================================================

  Widget _buildCard({required String title, Widget? action, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Expanded: card titles are localized and vary a lot in length.
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: color.textPrimaryColor,
                  ),
                ),
              ),
              if (action != null) action,
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  /// fl_chart renders nothing usable when maxY is 0 or non-finite (an all-zero
  /// day for a new shop), so every axis gets a floor.
  double _safeMaxY(double raw) {
    if (!raw.isFinite || raw <= 0) return 100;
    return raw;
  }

  Widget _buildRevenueExpenseChart(HomeDashboardData data) {
    final l10n = AppLocalizations.of(context);
    final double peak =
        data.totalRevenue > data.totalExpenses ? data.totalRevenue : data.totalExpenses;
    final double maxY = _safeMaxY(peak * 1.2);

    return _buildCard(
      title: AppLocalizations.of(context).revenueVsExpenses,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: _chartHeight,
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Bars were a hard-coded 40px, which crowds a 320dp phone and
                // looks lost on a desktop. Scale to the space available.
                final double barWidth =
                    (constraints.maxWidth / 8).clamp(18.0, 46.0);

                return BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: maxY,
                    minY: 0,
                    barTouchData: BarTouchData(enabled: true),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: maxY / 4,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: Colors.grey.withOpacity(0.12),
                        strokeWidth: 1,
                      ),
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          // An interval keeps the axis from stacking a dozen
                          // labels on top of each other on short charts.
                          interval: maxY / 4,
                          reservedSize: 46,
                          getTitlesWidget: _leftAxisLabel,
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          getTitlesWidget: (value, meta) {
                            final titles = [l10n.revenue, l10n.expenses];
                            final i = value.toInt();
                            if (i < 0 || i >= titles.length) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                titles[i],
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      rightTitles:
                          const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles:
                          const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    barGroups: [
                      BarChartGroupData(
                        x: 0,
                        barRods: [
                          BarChartRodData(
                            toY: data.totalRevenue.isFinite ? data.totalRevenue : 0,
                            color: Colors.green.shade500,
                            width: barWidth,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ],
                      ),
                      BarChartGroupData(
                        x: 1,
                        barRods: [
                          BarChartRodData(
                            toY: data.totalExpenses.isFinite ? data.totalExpenses : 0,
                            color: Colors.red.shade400,
                            width: barWidth,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          // Wrap, not Row: two legend chips plus a large font setting will not
          // fit a 320dp card in one line.
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 20,
            runSpacing: 8,
            children: [
              _buildLegendDot(Colors.green.shade500, l10n.revenue),
              _buildLegendDot(Colors.red.shade400, l10n.expenses),
            ],
          ),
        ],
      ),
    );
  }

  Widget _leftAxisLabel(double value, TitleMeta meta) {
    if (value == meta.max) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Text(
        // Compact labels are what let reservedSize stay small: a raw
        // "1284500" needs ~60px at 10sp and spills into the plot area.
        NumberFormatter.compact(value),
        textAlign: TextAlign.right,
        maxLines: 1,
        style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
      ),
    );
  }

  Widget _buildSalesTrendChart(HomeDashboardData data) {
    final trend = data.revenueTrend;

    if (trend.isEmpty) {
      return _buildCard(
        title: AppLocalizations.of(context).salesTrendLast7Days,
        child: SizedBox(
          height: _chartHeight,
          child: Center(
            child: Text(
              AppLocalizations.of(context).noDataAvailable,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
            ),
          ),
        ),
      );
    }

    final spots = <FlSpot>[
      for (int i = 0; i < trend.length; i++)
        FlSpot(i.toDouble(), trend[i].isFinite ? trend[i] : 0),
    ];

    final double peak = trend.where((v) => v.isFinite).fold<double>(
          0,
          (max, v) => v > max ? v : max,
        );
    final double maxY = _safeMaxY(peak * 1.2);

    return _buildCard(
      title: AppLocalizations.of(context).salesTrendLast7Days,
      child: SizedBox(
        height: _chartHeight,
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: (trend.length - 1).toDouble(),
            minY: 0,
            maxY: maxY,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: maxY / 4,
              getDrawingHorizontalLine: (value) => FlLine(
                color: Colors.grey.withOpacity(0.12),
                strokeWidth: 1,
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: maxY / 4,
                  reservedSize: 46,
                  getTitlesWidget: _leftAxisLabel,
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 1,
                  reservedSize: 28,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    if (i < 0 || i >= trend.length || i != value) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        _trendDayLabel(context, i, trend.length),
                        style: TextStyle(fontSize: 10, color: Colors.grey.shade700),
                      ),
                    );
                  },
                ),
              ),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                curveSmoothness: 0.25,
                preventCurveOverShooting: true,
                color: color.primaryColor,
                barWidth: 3,
                dotData: FlDotData(show: trend.length <= 10),
                belowBarData: BarAreaData(
                  show: true,
                  color: color.primaryColor.withOpacity(0.10),
                ),
              ),
            ],
            lineTouchData: const LineTouchData(enabled: true),
          ),
        ),
      ),
    );
  }

  /// Labels the trend axis relative to today, using the locale's own weekday
  /// names. `narrowWeekdays` is Sunday-indexed (0 = Sunday), and DateTime.weekday
  /// is Mon=1..Sun=7, so `weekday % 7` maps Sunday(7)->0 and keeps Mon..Sat aligned.
  String _trendDayLabel(BuildContext context, int index, int length) {
    final day = DateTime.now().subtract(Duration(days: length - 1 - index));
    final narrowWeekdays = MaterialLocalizations.of(context).narrowWeekdays;
    return narrowWeekdays[day.weekday % 7];
  }

  Widget _buildLegendDot(Color dotColor, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700)),
      ],
    );
  }

  // ===========================================================================
  // STOCK STATUS
  // ===========================================================================

  Widget _buildStockStatusCard(HomeDashboardData data) {
    final l10n = AppLocalizations.of(context);
    final total = data.inStockCount + data.lowStockCount + data.outOfStockCount;

    double pct(int count) => total > 0 ? (count / total) * 100 : 0.0;

    final slices = <_StockSlice>[
      _StockSlice(l10n.inStock, data.inStockCount, pct(data.inStockCount),
          Colors.green.shade500),
      _StockSlice(l10n.lowStock, data.lowStockCount, pct(data.lowStockCount),
          Colors.orange.shade500),
      _StockSlice(l10n.outOfStock, data.outOfStockCount,
          pct(data.outOfStockCount), Colors.red.shade400),
    ];

    final sections = slices
        .where((s) => s.percentage > 0)
        .map(
          (s) => PieChartSectionData(
            value: s.percentage,
            // Below ~8% the label doesn't fit inside the arc.
            title: s.percentage >= 8 ? "${s.percentage.toStringAsFixed(0)}%" : "",
            color: s.color,
            radius: 58,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        )
        .toList();

    return _buildCard(
      title: AppLocalizations.of(context).inventoryStatus,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 180,
            child: sections.isEmpty
                ? Center(
                    child: Text(
                      AppLocalizations.of(context).noDataAvailable,
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                    ),
                  )
                : Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sections: sections,
                          sectionsSpace: 2,
                          centerSpaceRadius: 44,
                          startDegreeOffset: -90,
                        ),
                      ),
                      // Total in the donut hole — reads better than a bare ring
                      // and uses space that was previously empty.
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            NumberFormatter.quantity(total),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: color.textPrimaryColor,
                            ),
                          ),
                          Text(
                            AppLocalizations.of(context).products,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 14),
          // Was a Row with spaceEvenly and three unconstrained labels — the
          // single worst overflow on this screen. Wrap reflows instead.
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: slices
                .map((s) => _buildPieLegend(s.color, s.label, s.count))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPieLegend(Color dotColor, String label, int count) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          "$label: $count",
          style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700),
        ),
      ],
    );
  }

  // ===========================================================================
  // LOW STOCK ALERTS
  // ===========================================================================

  Widget _buildLowStockAlertsCard(HomeDashboardData data) {
    final l10n = AppLocalizations.of(context);
    final alerts = data.lowStockAlerts;

    return _buildCard(
      title: l10n.lowStockAlerts,
      action: alerts.isEmpty
          ? null
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                alerts.length.toString(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade800,
                ),
              ),
            ),
      child: alerts.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_rounded,
                      color: Colors.green.shade500, size: 18),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.noLowStock,
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                  ),
                ],
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < alerts.length; i++) ...[
                  if (i > 0) const Divider(height: 20),
                  _buildLowStockItem(alerts[i]),
                ],
              ],
            ),
    );
  }

  Widget _buildLowStockItem(LowStockAlert alert) {
    final l10n = AppLocalizations.of(context);
    final bool isOut = alert.currentStock <= 0;
    final Color accent = isOut ? Colors.red.shade400 : Colors.orange.shade600;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.warning_amber_rounded, color: accent, size: 17),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                alert.productName.isNotEmpty
                    ? alert.productName
                    : l10n.unknownProduct,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: color.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                "${l10n.minimumLevel}: ${NumberFormatter.quantity(alert.minimumStockLevel)}",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // Current stock, coloured by severity (red when out, orange when low).
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.10),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            NumberFormatter.quantity(alert.currentStock),
            maxLines: 1,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: accent,
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // RECENT ACTIVITY
  // ===========================================================================

  Widget _buildRecentActivitiesCard(HomeDashboardData data) {
    final l10n = AppLocalizations.of(context);

    DateTime parseDate(String s) =>
        DateTime.tryParse(s) ?? DateTime.fromMillisecondsSinceEpoch(0);

    // Merge sales and purchases and show the five most recent by date. The
    // backend returns each list newest-first; merging needs an explicit re-sort.
    final activities = <_Activity>[
      for (final sale in data.recentSales)
        _Activity(
          isSale: true,
          title: sale.partyName.isNotEmpty ? sale.partyName : l10n.customer,
          subtitle:
              sale.reference.isNotEmpty ? sale.reference : l10n.saleCompleted,
          amount: sale.amount,
          date: parseDate(sale.date),
        ),
      for (final purchase in data.recentPurchases)
        _Activity(
          isSale: false,
          title:
              purchase.partyName.isNotEmpty ? purchase.partyName : l10n.supplier,
          subtitle: purchase.reference.isNotEmpty
              ? purchase.reference
              : l10n.purchaseMade,
          amount: purchase.amount,
          date: parseDate(purchase.date),
        ),
    ]..sort((a, b) => b.date.compareTo(a.date));

    final recent = activities.take(5).toList();

    return _buildCard(
      title: AppLocalizations.of(context).recentActivity,
      child: recent.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  AppLocalizations.of(context).noRecentActivity,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                ),
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < recent.length; i++) ...[
                  if (i > 0) const SizedBox(height: 14),
                  _buildActivityItem(recent[i]),
                ],
              ],
            ),
    );
  }

  Widget _buildActivityItem(_Activity activity) {
    final accent = activity.isSale ? Colors.green.shade600 : Colors.blue.shade600;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            activity.isSale ? Icons.sell_rounded : Icons.shopping_cart_rounded,
            color: accent,
            size: 17,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                activity.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: color.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                activity.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // The amount column was unconstrained: a seven-figure sale pushed the
        // row past the card edge. Cap it and let the text shrink to fit.
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 120),
          child: Tooltip(
            message: NumberFormatter.money(activity.amount),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                NumberFormatter.compactMoney(activity.amount),
                maxLines: 1,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: accent,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // TOP PRODUCTS
  // ===========================================================================

  Widget _buildTopProductsCard(HomeDashboardData data) {
    final products = data.topProducts.take(5).toList();

    return _buildCard(
      title: AppLocalizations.of(context).topProducts,
      child: products.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  AppLocalizations.of(context).noProductsFound2,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                ),
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                // Two columns only when each still gets a usable width. The old
                // code keyed this off screen size and gave tablets a
                // childAspectRatio of 5, which squeezed the rows flat.
                final bool twoColumns = constraints.maxWidth >= 720;
                final double itemWidth = twoColumns
                    ? (constraints.maxWidth - 16) / 2
                    : constraints.maxWidth;

                return Wrap(
                  spacing: 16,
                  runSpacing: 14,
                  children: [
                    for (int i = 0; i < products.length; i++)
                      SizedBox(
                        width: itemWidth,
                        child: _buildProductItem(i + 1, products[i]),
                      ),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildProductItem(int rank, TopProductSummary product) {
    final l10n = AppLocalizations.of(context);
    final bool isTop = rank <= 3;
    final double sold = product.quantitySold;

    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: isTop ? Colors.amber.shade100 : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              rank.toString(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isTop ? Colors.amber.shade800 : Colors.grey.shade600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                product.productName.isNotEmpty
                    ? product.productName
                    : l10n.unknownProduct,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: color.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                "${l10n.sold}: ${NumberFormatter.quantity(sold)}",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.10),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            NumberFormatter.compact(sold),
            maxLines: 1,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.green.shade700,
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // QUICK ACTIONS
  // ===========================================================================

  // ===========================================================================
  // IMPORTANT QUICK ACTIONS (EXPANDABLE)
  // ===========================================================================

  Widget _buildImportantActionsCard() {
    final l10n = AppLocalizations.of(context);

    final allActions = <_QuickAction>[
      // Row 1: Add actions (Vibrant solid gradients with white icons and colorful glow)
      _QuickAction(
        title: l10n.actionAddCategory,
        icon: Icons.category_rounded,
        gradientColors: const [Color(0xFF14B8A6), Color(0xFF0E8290)],
        iconColor: Colors.white,
        isSolid: true,
        builder: () => const AddProductCategoryScreen(),
      ),
      _QuickAction(
        title: l10n.actionAddBrand,
        icon: Icons.verified_rounded,
        gradientColors: const [Color(0xFFA855F7), Color(0xFF7C3AED)],
        iconColor: Colors.white,
        isSolid: true,
        builder: () => const AddBrandScreen(),
      ),
      _QuickAction(
        title: l10n.actionAddProduct,
        icon: Icons.inventory_2_rounded,
        gradientColors: const [Color(0xFFF59E0B), Color(0xFFD97706)],
        iconColor: Colors.white,
        isSolid: true,
        builder: () => const AddProductScreen(),
      ),
      _QuickAction(
        title: l10n.actionAddPurchase,
        icon: Icons.shopping_bag_rounded,
        gradientColors: const [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
        iconColor: Colors.white,
        isSolid: true,
        builder: () => const AddPurchaseScreen(),
      ),
      _QuickAction(
        title: l10n.actionAddSale,
        icon: Icons.point_of_sale_rounded,
        gradientColors: const [Color(0xFF10B981), Color(0xFF059669)],
        iconColor: Colors.white,
        isSolid: true,
        builder: () => const AddSaleScreen(),
      ),

      // Row 2: View actions (Soft colorful tinted gradients with matching borders)
      _QuickAction(
        title: l10n.actionViewProduct,
        icon: Icons.list_alt_rounded,
        gradientColors: const [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
        iconColor: const Color(0xFFD97706),
        borderColor: const Color(0xFFF59E0B).withValues(alpha: 0.35),
        isSolid: false,
        builder: () => const ViewProductScreen(),
      ),
      _QuickAction(
        title: l10n.actionViewBrand,
        icon: Icons.branding_watermark_rounded,
        gradientColors: const [Color(0xFFFAF5FF), Color(0xFFF3E8FF)],
        iconColor: const Color(0xFF7C3AED),
        borderColor: const Color(0xFFA855F7).withValues(alpha: 0.35),
        isSolid: false,
        builder: () => const ViewBrandScreen(),
      ),
      _QuickAction(
        title: l10n.actionViewCategory,
        icon: Icons.grid_view_rounded,
        gradientColors: const [Color(0xFFF0FDFA), Color(0xFFCCFBF1)],
        iconColor: const Color(0xFF0E8290),
        borderColor: const Color(0xFF14B8A6).withValues(alpha: 0.35),
        isSolid: false,
        builder: () => const ViewProductCategoryScreen(),
      ),
      _QuickAction(
        title: l10n.actionViewPurchase,
        icon: Icons.receipt_rounded,
        gradientColors: const [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
        iconColor: const Color(0xFF1D4ED8),
        borderColor: const Color(0xFF3B82F6).withValues(alpha: 0.35),
        isSolid: false,
        builder: () => const ViewPurchaseScreen(),
      ),
      _QuickAction(
        title: l10n.actionViewSale,
        icon: Icons.receipt_long_rounded,
        gradientColors: const [Color(0xFFECFDF5), Color(0xFFD1FAE5)],
        iconColor: const Color(0xFF059669),
        borderColor: const Color(0xFF10B981).withValues(alpha: 0.35),
        isSolid: false,
        builder: () => const ViewSaleScreen(),
      ),
    ];

    final visibleActions =
        _showAllActions ? allActions : allActions.take(5).toList();

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.primaryColor.withValues(alpha: 0.12),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.primaryColor.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF14B8A6), color.primaryColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: [
                    BoxShadow(
                      color: color.primaryColor.withValues(alpha: 0.30),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.bolt_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.quickActions,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                        letterSpacing: 0.1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      l10n.quickActionsSubtitle,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w400,
                        color: Colors.grey.shade500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.primaryColor.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: color.primaryColor.withValues(alpha: 0.18),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    _showAllActions
                        ? l10n.tenActions
                        : l10n.top5Actions,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: color.primaryColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(
            color: Colors.grey.shade100,
            height: 1,
            thickness: 1,
          ),
          const SizedBox(height: 10),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: LayoutBuilder(
              builder: (context, constraints) {
                const int columns = 5;
                final double spacing = constraints.maxWidth < 360 ? 4 : 8;

                // floorToDouble avoids sub-pixel overflow from rounding.
                final double itemWidth =
                ((constraints.maxWidth - spacing * (columns - 1)) / columns)
                    .floorToDouble();

                // Chunk the actions into rows of 5.
                final rows = <List<_QuickAction>>[
                  for (int i = 0; i < visibleActions.length; i += columns)
                    visibleActions.sublist(
                      i,
                      (i + columns).clamp(0, visibleActions.length),
                    ),
                ];

                return Column(
                  children: [
                    for (int r = 0; r < rows.length; r++)
                      Padding(
                        padding: EdgeInsets.only(top: r == 0 ? 0 : 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (int c = 0; c < columns; c++) ...[
                              if (c > 0) SizedBox(width: spacing),
                              SizedBox(
                                width: itemWidth,
                                // Empty slot keeps the last row aligned to the grid.
                                child: c < rows[r].length
                                    ? _buildActionTile(rows[r][c], itemWidth)
                                    : null,
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: InkWell(
              onTap: () {
                setState(() {
                  _showAllActions = !_showAllActions;
                });
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.primaryColor.withValues(alpha: 0.09),
                      color.primaryColor.withValues(alpha: 0.04),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: color.primaryColor.withValues(alpha: 0.20),
                    width: 1,
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _showAllActions
                            ? l10n.showLess
                            : l10n.showAllActions,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: color.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 4),
                      AnimatedRotation(
                        turns: _showAllActions ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 250),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: color.primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Colors.white,
                            size: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(_QuickAction action, double tileWidth) {
    // Icon box shrinks on small phones, caps on tablets/desktop.
    final double boxSize = (tileWidth * 0.92).clamp(38.0, 56.0);
    final double iconSize = boxSize * 0.48;
    final double fontSize = tileWidth < 56 ? 9.5 : 10.5;
    final double radius = boxSize * 0.30;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.push(
            context,
            AppPageRoute(builder: (_) => action.builder()),
          ).then((_) {
            if (!mounted) return;
            context.read<HomeScreenBloc>().add(const LoadHomeDashboard());
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: boxSize,
                height: boxSize,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: action.gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(radius),
                  border: action.borderColor != null
                      ? Border.all(color: action.borderColor!, width: 1.2)
                      : null,
                  boxShadow: action.isSolid
                      ? [
                    BoxShadow(
                      color: action.gradientColors.last
                          .withValues(alpha: 0.32),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                      : null,
                ),
                child: Icon(action.icon, color: action.iconColor, size: iconSize),
              ),
              const SizedBox(height: 6),
              Text(
                action.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  color: action.isSolid
                      ? const Color(0xFF1E293B)
                      : const Color(0xFF475569),
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// VIEW MODELS
// =============================================================================

class _StatItem {
  final String title;
  final double value;
  final String change;
  final Color changeColor;
  final IconData icon;
  final Color color;
  final bool isCurrency;

  _StatItem({
    required this.title,
    required this.value,
    required this.change,
    required this.changeColor,
    required this.icon,
    required this.color,
    this.isCurrency = true,
  });
}

class _StockSlice {
  final String label;
  final int count;
  final double percentage;
  final Color color;

  _StockSlice(this.label, this.count, this.percentage, this.color);
}

class _Activity {
  final bool isSale;
  final String title;
  final String subtitle;
  final double amount;
  final DateTime date;

  _Activity({
    required this.isSale,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.date,
  });
}

class _QuickAction {
  final String title;
  final IconData icon;
  final List<Color> gradientColors;
  final Color iconColor;
  final Color? borderColor;
  final bool isSolid;
  final Widget Function() builder;

  _QuickAction({
    required this.title,
    required this.icon,
    required this.gradientColors,
    required this.iconColor,
    this.borderColor,
    this.isSolid = true,
    required this.builder,
  });
}

class _SetupStepItem {
  final int stepNumber;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isDone;
  final bool isActive;
  final bool isLocked;
  final VoidCallback onTap;

  _SetupStepItem({
    required this.stepNumber,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isDone,
    required this.isActive,
    required this.isLocked,
    required this.onTap,
  });
}
