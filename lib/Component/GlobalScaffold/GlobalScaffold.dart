import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Bloc/Authentication/AuthBloc.dart';
import 'package:deep_manage_app/Bloc/Authentication/AuthState.dart';
import 'package:deep_manage_app/Bloc/Subscription/SubscriptionCubit.dart';
import 'package:deep_manage_app/Component/DrawerTiles/CustomExpensionTile.dart';
import 'package:deep_manage_app/Component/PremiumGate/PremiumGate.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/View/Brand/AddBrandScreen.dart';
import 'package:deep_manage_app/View/Brand/ViewBrandScreen.dart';
import 'package:deep_manage_app/View/DepositCategory/AddDepositCategoryScreen.dart';
import 'package:deep_manage_app/View/DepositCategory/ViewDepositCategoryScreen.dart';
import 'package:deep_manage_app/View/Expense/ViewExpenseScreen.dart';
import 'package:deep_manage_app/View/ExpenseCategory/AddExpenseCategoryScreen.dart';
import 'package:deep_manage_app/View/ExpenseCategory/ViewExpenseCategory.dart';
import 'package:deep_manage_app/View/Outlet/AddOutletScreen.dart';
import 'package:deep_manage_app/View/Outlet/ViewOutletScreen.dart';
import 'package:deep_manage_app/View/PaymentType/AddPaymentTypeScreen.dart';
import 'package:deep_manage_app/View/PaymentType/ViewPaymentTypeScreen.dart';
import 'package:deep_manage_app/View/Product/ViewProductScreen.dart';
import 'package:deep_manage_app/View/ProductCategory/AddProductCategoryScreen.dart';
import 'package:deep_manage_app/View/ProductCategory/ViewProductCategoryScreen.dart';
import 'package:deep_manage_app/View/Purchase/AddPurchaseScreen.dart';
import 'package:deep_manage_app/View/Reports/ProfitLossReportScreen.dart';
import 'package:deep_manage_app/View/Reports/PurchaseReportScreen.dart';
import 'package:deep_manage_app/View/Reports/SaleReportScreen.dart';
import 'package:deep_manage_app/View/Reports/StockReportScreen.dart';
import 'package:deep_manage_app/View/Reports/DeadStockReportScreen.dart';
import 'package:deep_manage_app/View/Reports/SupplierReport.dart';
import 'package:deep_manage_app/View/Reports/CustomerReportScreen.dart';
import 'package:deep_manage_app/View/Reports/ExpenseReportScreen.dart';
import 'package:deep_manage_app/View/Role/ViewRoleScreen.dart';
import 'package:deep_manage_app/View/Sale/AddSaleScreen.dart';
import 'package:deep_manage_app/View/Sale/ViewSaleScreen.dart';
import 'package:deep_manage_app/View/User/AddUserScreen.dart';
import 'package:deep_manage_app/View/Warehouse/AddWarehouseScreen.dart';
import 'package:deep_manage_app/View/Warehouse/ViewWarehouseScreen.dart';
import 'package:deep_manage_app/View/WeightLess/AddWeightLessScreen.dart';
import 'package:deep_manage_app/View/WeightLess/ViewWeightLessScreen.dart';
import 'package:deep_manage_app/View/WeightWastage/ViewWeightWastageScreen.dart';
import 'package:deep_manage_app/View/WeightWastage/WeightWastageScreen.dart';
import 'package:deep_manage_app/View/TaxRate/ViewTaxRateScreen.dart';
import 'package:deep_manage_app/View/Coupon/ViewCouponScreen.dart';
import 'package:deep_manage_app/View/PaymentCollection/ViewPaymentCollectionScreen.dart';
import 'package:deep_manage_app/View/StockAdjustment/ViewStockAdjustmentScreen.dart';
import 'package:deep_manage_app/View/StockAdjustment/AddStockAdjustmentScreen.dart';
import 'package:deep_manage_app/View/StockTransfer/ViewStockTransferScreen.dart';
import 'package:deep_manage_app/View/StockTransfer/AddStockTransferScreen.dart';
import 'package:deep_manage_app/View/StockLedger/StockLedgerScreen.dart';
import 'package:deep_manage_app/View/PurchaseReturn/ViewPurchaseReturnScreen.dart';
import 'package:deep_manage_app/View/PurchaseReturn/AddPurchaseReturnScreen.dart';
import 'package:deep_manage_app/Service/ConnectivityService.dart';
import 'package:deep_manage_app/View/NoInternet/NoInternetScreen.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../View/Deposit/AddDepositScreen.dart';
import '../../View/Deposit/ViewDepositScreen.dart';
import '../../View/Expense/AddExpenseScreen.dart';
import '../../View/Product/AddProductScreen.dart';
import '../../View/Purchase/ViewPurchaseScreen.dart';
import '../../View/Role/AddRoleScreen.dart';
import '../../View/SaleReturn/AddSaleReturnScreen.dart';
import '../../View/SaleReturn/ViewSaleReturnScreen.dart';
import '../../View/User/ViewUserScreen.dart';
import '../../View/Settings/TrashScreen.dart';
import '../AppBar/CustomAppBar.dart';
import '../Offline/OfflineStatusBanner.dart';
import '../NavigationBar/AppBottomBar.dart';
import '../NavigationBar/CustomBottomNavigationBar.dart';

class GlobalScaffold extends StatelessWidget{
  final String? title;
  final Widget? titleWidget;
  final Widget body;
  final List<Widget>? actions;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final bool showNavBar;
  final VoidCallback? onRetry;
  /// Bottom-right action, e.g. a [ListAddButton] on list screens.
  final Widget? floatingActionButton;
  /// Keeps the screen usable without internet (POS, Add sale), with an
  /// offline strip on top. Other screens show the no-internet page instead.
  final bool allowOffline;
  /// Shows the offline / sync status strip above the content. Off for the
  /// Offline sales screen, which shows the same status itself.
  final bool showOfflineStatus;

  GlobalScaffold({
    super.key,
    this.title,
    this.titleWidget,
    required this.body,
    this.actions,
    this.showBackButton = true,
    this.onBackPressed,
    this.showNavBar = true,
    this.onRetry,
    this.floatingActionButton,
    this.allowOffline = false,
    this.showOfflineStatus = true,
  });

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final Set<String> perms = (authState is AuthSuccess)
        ? authState.user.permissions.toSet()
        : <String>{};
    final isPro = context.watch<SubscriptionCubit>().state.isProfessional;

    final l10n = AppLocalizations.of(context);
    const Widget lockIcon =
        Icon(Icons.lock_rounded, size: 16, color: color.primaryColor);

    void open(Widget Function() screen) =>
        Navigator.push(context, AppPageRoute(builder: (_) => screen()));

    // One menu entry per feature. Opens the list screen (the Add button lives
    // there). A user who can add but not view goes straight to the add screen,
    // so nobody loses access they had before. A null permission = not gated.
    DrawerSubMenuItem? entry({
      required IconData icon,
      required String title,
      String? viewPerm,
      String? createPerm,
      required Widget Function() list,
      Widget Function()? add,
      bool premiumList = false,
      bool premiumAdd = false,
    }) {
      final bool canView = viewPerm == null || perms.contains(viewPerm);
      final bool canAdd =
          add != null && (createPerm == null || perms.contains(createPerm));

      final Widget Function() target;
      final bool premium;
      if (canView) {
        target = list;
        premium = premiumList;
      } else if (canAdd) {
        target = add!;
        premium = premiumAdd;
      } else {
        return null;
      }

      if (premium && !isPro) {
        return DrawerSubMenuItem(
          icon: icon,
          title: title,
          trailing: lockIcon,
          onTap: () => PremiumGate.showPaywall(context),
        );
      }
      return DrawerSubMenuItem(icon: icon, title: title, onTap: () => open(target));
    }

    // Premium-gated report item. Shows a lock icon; tapping shows the paywall.
    DrawerSubMenuItem? premiumItem(String permission, IconData icon, String title, Widget Function() screen) {
      if (!perms.contains(permission)) return null;
      if (isPro) {
        return DrawerSubMenuItem(icon: icon, title: title, onTap: () => open(screen));
      }
      return DrawerSubMenuItem(
        icon: icon,
        title: title,
        trailing: lockIcon,
        onTap: () => PremiumGate.showPaywall(context),
      );
    }

    Widget? group(String title, List<DrawerSubMenuItem?> items) {
      final valid = items.whereType<DrawerSubMenuItem>().toList();
      if (valid.isEmpty) return null;
      return DrawerMenuGroup(
        title: title,
        children: valid.map((i) => DrawerMenuTile(item: i)).toList(),
      );
    }

    Widget? reportsGroup() {
      final valid = <DrawerSubMenuItem?>[
        premiumItem('VIEW_PURCHASE_REPORT', Icons.shopping_cart_outlined, l10n.purchaseReports, () => const PurchaseReport()),
        premiumItem('VIEW_SALE_REPORT', Icons.receipt_long_outlined, l10n.saleReports, () => const SaleReportScreen()),
        premiumItem('VIEW_SUPPLIER_REPORT', Icons.local_shipping_outlined, l10n.supplierReports, () => const SupplierReportScreen()),
        premiumItem('VIEW_CUSTOMER_SALE_REPORT', Icons.people_outline_rounded, l10n.customerReports, () => const CustomerReportScreen()),
        premiumItem('VIEW_EXPENSE_REPORT', Icons.account_balance_wallet_outlined, l10n.expenseReports, () => const ExpenseReport()),
        premiumItem('VIEW_PROFIT_LOSS_REPORT', Icons.trending_up_rounded, l10n.profitLossReports, () => const ProfitLossReportScreen()),
        premiumItem('VIEW_STOCK_REPORT', Icons.inventory_2_outlined, l10n.stockReports, () => const StockReportScreen()),
        premiumItem('VIEW_STOCK_REPORT', Icons.hourglass_bottom_rounded, l10n.deadStockReports, () => const DeadStockReportScreen()),
        premiumItem('VIEW_STOCK', Icons.menu_book_rounded, l10n.stockLedger, () => const StockLedgerScreen()),
      ].whereType<DrawerSubMenuItem>().toList();
      if (valid.isEmpty) return null;
      return DrawerMenuGroup(
        title: l10n.reports,
        children: [
          DrawerExpansionTile(icon: Icons.bar_chart_rounded, title: l10n.reports, children: valid),
        ],
      );
    }

    final drawerItems = <Widget?>[
      AppDrawerHeader(title: l10n.menu),

      // Products
      group(l10n.menuGroupProduct, [
        entry(icon: Icons.inventory_2_rounded, title: l10n.product,
            viewPerm: 'VIEW_PRODUCT', createPerm: 'CREATE_PRODUCT',
            list: () => const ViewProductScreen(), add: () => const AddProductScreen()),
        entry(icon: Icons.category_rounded, title: l10n.productCategory,
            viewPerm: 'VIEW_CATEGORY', createPerm: 'CREATE_CATEGORY',
            list: () => const ViewProductCategoryScreen(), add: () => const AddProductCategoryScreen()),
        entry(icon: Icons.sell_rounded, title: l10n.brand,
            viewPerm: 'VIEW_BRAND', createPerm: 'CREATE_BRAND',
            list: () => const ViewBrandScreen(), add: () => const AddBrandScreen()),
      ]),

      // Purchase
      group(l10n.menuGroupPurchase, [
        entry(icon: Icons.shopping_cart_rounded, title: l10n.purchase,
            viewPerm: 'VIEW_PURCHASE', createPerm: 'CREATE_PURCHASE',
            list: () => const ViewPurchaseScreen(), add: () => const AddPurchaseScreen()),
        entry(icon: Icons.keyboard_return_rounded, title: l10n.purchaseReturns,
            viewPerm: 'VIEW_PURCHASE', createPerm: 'CREATE_PURCHASE',
            list: () => const ViewPurchaseReturnScreen(), add: () => const AddPurchaseReturnScreen()),
      ]),

      // Sales
      group(l10n.menuGroupSales, [
        entry(icon: Icons.point_of_sale_rounded, title: l10n.sale,
            viewPerm: 'VIEW_SALE', createPerm: 'CREATE_SALE',
            list: () => const ViewSaleScreen(), add: () => const AddSaleScreen()),
        entry(icon: Icons.assignment_return_rounded, title: l10n.saleReturn,
            viewPerm: 'VIEW_SALE', createPerm: 'CREATE_SALE',
            list: () => const ViewSaleReturnScreen(), add: () => const AddSaleReturnScreen()),
        entry(icon: Icons.payments_rounded, title: l10n.paymentCollection,
            list: () => const ViewPaymentCollectionScreen()),
        entry(icon: Icons.credit_card_rounded, title: l10n.paymentType,
            viewPerm: 'VIEW_PAYMENT_TYPE', createPerm: 'CREATE_PAYMENT_TYPE',
            list: () => const ViewPaymentTypeScreen(), add: () => const AddPaymentTypeScreen()),
        entry(icon: Icons.percent_rounded, title: l10n.taxRate,
            list: () => const ViewTaxRateScreen()),
        entry(icon: Icons.local_offer_rounded, title: l10n.coupon,
            list: () => const ViewCouponScreen()),
      ]),

      // Stock
      group(l10n.menuGroupStock, [
        entry(icon: Icons.tune_rounded, title: l10n.stockAdjustment,
            viewPerm: 'VIEW_STOCK', createPerm: 'CREATE_STOCK',
            list: () => const ViewStockAdjustmentScreen(), add: () => const AddStockAdjustmentScreen()),
        entry(icon: Icons.local_shipping_rounded, title: l10n.stockTransfer,
            viewPerm: 'VIEW_STOCK', createPerm: 'CREATE_STOCK',
            list: () => const ViewStockTransferScreen(), add: () => const AddStockTransferScreen(),
            premiumList: true, premiumAdd: true),
        entry(icon: Icons.scale_rounded, title: l10n.weightLess,
            viewPerm: 'VIEW_WEIGHT_LESS', createPerm: 'CREATE_WEIGHT_LESS',
            list: () => const ViewWeightLessScreen(), add: () => const AddWeightLessScreen()),
        entry(icon: Icons.balance_rounded, title: l10n.weightWastage,
            viewPerm: 'VIEW_WEIGHT_WASTAGE', createPerm: 'CREATE_WEIGHT_WASTAGE',
            list: () => const ViewWeightWastageScreen(), add: () => const AddWeightWastageScreen()),
      ]),

      // Setup
      group(l10n.menuGroupSetup, [
        entry(icon: Icons.warehouse_rounded, title: l10n.warehouse,
            viewPerm: 'VIEW_WAREHOUSE', createPerm: 'CREATE_WAREHOUSE',
            list: () => const ViewWarehouseScreen(), add: () => const AddWarehouseScreen()),
        entry(icon: Icons.storefront_rounded, title: l10n.outlet,
            viewPerm: 'VIEW_OUTLET', createPerm: 'CREATE_OUTLET',
            list: () => const ViewOutletScreen(), add: () => const AddOutletScreen(),
            premiumAdd: true),
        entry(icon: Icons.person_rounded, title: l10n.user,
            viewPerm: 'VIEW_USER', createPerm: 'CREATE_USER',
            list: () => const ViewUserScreen(), add: () => const AddUserScreen(),
            premiumAdd: true),
        entry(icon: Icons.badge_rounded, title: l10n.role,
            viewPerm: 'VIEW_ROLE', createPerm: 'CREATE_ROLE',
            list: () => const ViewRoleScreen(), add: () => const AddRoleScreen(),
            premiumAdd: true),
        entry(icon: Icons.delete_outline_rounded, title: l10n.trash,
            list: () => const TrashScreen()),
      ]),

      // Accounts
      group(l10n.menuGroupAccounts, [
        entry(icon: Icons.account_balance_wallet_rounded, title: l10n.expense,
            viewPerm: 'VIEW_EXPENSE', createPerm: 'CREATE_EXPENSE',
            list: () => const ViewExpenseScreen(), add: () => const AddExpenseScreen()),
        entry(icon: Icons.folder_open_rounded, title: l10n.expenseCategory,
            viewPerm: 'VIEW_EXPENSE_CATEGORY', createPerm: 'CREATE_EXPENSE_CATEGORY',
            list: () => const ViewExpenseCategoryScreen(), add: () => const AddExpenseCategoryScreen()),
        entry(icon: Icons.savings_rounded, title: l10n.deposit,
            viewPerm: 'VIEW_DEPOSIT', createPerm: 'CREATE_DEPOSIT',
            list: () => const ViewDepositScreen(), add: () => const AddDepositScreen()),
        entry(icon: Icons.folder_special_rounded, title: l10n.depositCategory,
            viewPerm: 'VIEW_DEPOSIT_CATEGORY', createPerm: 'CREATE_DEPOSIT_CATEGORY',
            list: () => const ViewDepositCategoryScreen(), add: () => const AddDepositCategoryScreen()),
      ]),

      // Reports (all premium)
      reportsGroup(),

    ].whereType<Widget>().toList();

    return PopScope(
      canPop: ModalRoute.of(context)?.canPop ?? false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && showBackButton) {
          Navigator.of(context).pushAndRemoveUntil(
            AppPageRoute(builder: (_) => const CustomBottomNavigationBar()),
            (route) => false,
          );
        }
      },
      child: Scaffold(
        // Bottom stop of the page gradient: also fills the transparent strip
        // around the raised POS button in the bottom bar.
        backgroundColor: color.pageBackgroundBottom,
        appBar: CustomAppBar(
          title: title,
          titleWidget: titleWidget,
          actions: actions,
          showBackButton: showBackButton,
          onBackPressed: onBackPressed,
        ),
        endDrawer: Drawer(
          backgroundColor: color.pageBackgroundTop,
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.section * 3),
            children: drawerItems,
          ),
        ),
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppGradients.page),
          child: _constrainedBody(context),
        ),
        floatingActionButton: floatingActionButton,
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        bottomNavigationBar:
            showNavBar ? const AppBottomBar(popToRoot: true) : null,
      ),
    );
  }

  // On wide screens (web/desktop) keep content centered within a readable
  // max width instead of stretching forms and lists edge-to-edge. Phones and
  // tablets keep the full-bleed layout.
  Widget _constrainedBody(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final Widget mainContent = (width <= 900)
        ? body
        : Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: body,
            ),
          );

    // The strip sits in a fixed slot above the content (empty when there is
    // nothing to say), so it appearing or going away never rebuilds the page
    // underneath and loses its state, e.g. the POS cart.
    final Widget content = showOfflineStatus
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const OfflineStatusBanner(),
              // Loose, like the Scaffold body slot itself, so pages size
              // exactly as they did without the strip.
              Flexible(child: mainContent),
            ],
          )
        : mainContent;

    if (allowOffline) return content;

    return StreamBuilder<bool>(
      stream: ConnectivityService.onConnectivityChanged,
      initialData: ConnectivityService.isCurrentlyOnline,
      builder: (context, snapshot) {
        final isOnline = snapshot.data ?? true;
        if (!isOnline) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: NoInternetWidget(
                showLanguageToggle: true,
                onRetry: () async {
                  final reachable = await ConnectivityService.checkConnectivity();
                  if (reachable) {
                    onRetry?.call();
                  }
                },
              ),
            ),
          );
        }

        return content;
      },
    );
  }

}