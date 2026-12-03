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
import 'package:deep_manage_app/View/TaxRate/AddTaxRateScreen.dart';
import 'package:deep_manage_app/View/Coupon/ViewCouponScreen.dart';
import 'package:deep_manage_app/View/Coupon/AddCouponScreen.dart';
import 'package:deep_manage_app/View/PaymentCollection/ViewPaymentCollectionScreen.dart';
import 'package:deep_manage_app/View/PaymentCollection/AddPaymentCollectionScreen.dart';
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
import '../../Styles/AppText.dart';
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
  });

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final Set<String> perms = (authState is AuthSuccess)
        ? authState.user.permissions.toSet()
        : <String>{};
    final isPro = context.watch<SubscriptionCubit>().state.isProfessional;

    // Returns a drawer item guarded by a role permission.
    DrawerSubMenuItem? subItem(String permission, IconData icon, String title, VoidCallback onTap) {
      if (!perms.contains(permission)) return null;
      return DrawerSubMenuItem(icon: icon, title: title, onTap: onTap);
    }

    // Returns a premium-gated drawer item. Shows lock icon; tapping shows paywall.
    DrawerSubMenuItem? premiumItem(String permission, IconData icon, String title, VoidCallback onTap) {
      if (!perms.contains(permission)) return null;
      if (isPro) {
        return DrawerSubMenuItem(icon: icon, title: title, onTap: onTap);
      }
      // Locked: show the item dimmed with a lock icon suffix; tap opens paywall.
      return DrawerSubMenuItem(
        icon: icon,
        title: title,
        trailing: const Icon(Icons.lock_rounded, size: 14, color: color.primaryColor),
        onTap: () => PremiumGate.showPaywall(context),
      );
    }

    DrawerSubMenuItem unGatedItem(IconData icon, String title, VoidCallback onTap) {
      return DrawerSubMenuItem(icon: icon, title: title, onTap: onTap);
    }

    Widget? section(IconData icon, String title, List<DrawerSubMenuItem?> items) {
      final validItems = items.whereType<DrawerSubMenuItem>().toList();
      if (validItems.isEmpty) return null;
      return DrawerExpansionTile(icon: icon, title: title, children: validItems);
    }

    final drawerItems = <Widget?>[
      Container(
        height: 150,
        padding: const EdgeInsets.only(left: 16, bottom: 14),
        alignment: Alignment.bottomLeft,
        decoration: BoxDecoration(
          color: color.primaryColor,
        ),
        child: Text(
          AppLocalizations.of(context).menu,
          style: AppText.HeadingTextWhite(),
        ),
      ),
      // Reports — ALL premium
      section(Icons.bar_chart_rounded, AppLocalizations.of(context).reports, [
        premiumItem('VIEW_PURCHASE_REPORT', Icons.remove_red_eye_outlined, AppLocalizations.of(context).purchaseReports, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const PurchaseReport()));
        }),
        premiumItem('VIEW_SALE_REPORT', Icons.remove_red_eye_outlined, AppLocalizations.of(context).saleReports, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const SaleReportScreen()));
        }),
        premiumItem('VIEW_SUPPLIER_REPORT', Icons.remove_red_eye_outlined, AppLocalizations.of(context).supplierReports, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const SupplierReportScreen()));
        }),
        premiumItem('VIEW_CUSTOMER_SALE_REPORT', Icons.remove_red_eye_outlined, AppLocalizations.of(context).customerReports, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const CustomerReportScreen()));
        }),
        premiumItem('VIEW_EXPENSE_REPORT', Icons.remove_red_eye_outlined, AppLocalizations.of(context).expenseReports, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ExpenseReport()));
        }),
        premiumItem('VIEW_PROFIT_LOSS_REPORT', Icons.remove_red_eye_outlined, AppLocalizations.of(context).profitLossReports, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ProfitLossReportScreen()));
        }),
        premiumItem('VIEW_STOCK_REPORT', Icons.remove_red_eye_outlined, AppLocalizations.of(context).stockReports, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const StockReportScreen()));
        }),
        premiumItem('VIEW_STOCK_REPORT', Icons.remove_red_eye_outlined, AppLocalizations.of(context).deadStockReports, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const DeadStockReportScreen()));
        }),
        premiumItem('VIEW_STOCK', Icons.remove_red_eye_outlined, AppLocalizations.of(context).stockLedger, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const StockLedgerScreen()));
        }),
      ]),
      // Role — Add/Edit is premium; View is free
      section(Icons.security_update_good_outlined, AppLocalizations.of(context).role, [
        subItem('VIEW_ROLE', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewRole, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewRoleScreen()));
        }),
        premiumItem('CREATE_ROLE', Icons.add_box_outlined, AppLocalizations.of(context).addRole, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddRoleScreen()));
        }),
      ]),
      // User — Add is premium; View is free
      section(Icons.person_sharp, AppLocalizations.of(context).user, [
        subItem('VIEW_USER', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewUser, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewUserScreen()));
        }),
        premiumItem('CREATE_USER', Icons.add_box_outlined, AppLocalizations.of(context).addUser, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddUserScreen()));
        }),
      ]),
      // Warehouse
      section(Icons.warehouse, AppLocalizations.of(context).warehouse, [
        subItem('VIEW_WAREHOUSE', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewWarehouse, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewWarehouseScreen()));
        }),
        subItem('CREATE_WAREHOUSE', Icons.add_box_outlined, AppLocalizations.of(context).addWarehouse, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddWarehouseScreen()));
        }),
      ]),
      // Outlet — View is free (needed for sale/purchase context); Add is premium
      section(Icons.shopping_basket_rounded, AppLocalizations.of(context).outlet, [
        subItem('VIEW_OUTLET', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewOutlet, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewOutletScreen()));
        }),
        premiumItem('CREATE_OUTLET', Icons.add_box_outlined, AppLocalizations.of(context).addOutlet, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddOutletScreen()));
        }),
      ]),
      // Expense
      section(Icons.money_rounded, AppLocalizations.of(context).expense, [
        subItem('VIEW_EXPENSE', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewExpense, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewExpenseScreen()));
        }),
        subItem('CREATE_EXPENSE', Icons.add_box_outlined, AppLocalizations.of(context).addExpense, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddExpenseScreen()));
        }),
      ]),
      // Expense Category
      section(Icons.category_rounded, AppLocalizations.of(context).expenseCategory, [
        subItem('VIEW_EXPENSE_CATEGORY', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewExpenseCategory, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewExpenseCategoryScreen()));
        }),
        subItem('CREATE_EXPENSE_CATEGORY', Icons.add_box_outlined, AppLocalizations.of(context).addExpenseCategory, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddExpenseCategoryScreen()));
        }),
      ]),
      // Deposit
      section(Icons.credit_card_sharp, AppLocalizations.of(context).deposit, [
        subItem('VIEW_DEPOSIT', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewDeposit, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewDepositScreen()));
        }),
        subItem('CREATE_DEPOSIT', Icons.add_box_outlined, AppLocalizations.of(context).addDeposit, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddDepositScreen()));
        }),
      ]),
      // Deposit Category
      section(Icons.category_rounded, AppLocalizations.of(context).depositCategory, [
        subItem('VIEW_DEPOSIT_CATEGORY', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewDepositCategory, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewDepositCategoryScreen()));
        }),
        subItem('CREATE_DEPOSIT_CATEGORY', Icons.add_box_outlined, AppLocalizations.of(context).addDepositCategory, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddDepositCategoryScreen()));
        }),
      ]),
      // Brand
      section(Icons.branding_watermark_rounded, AppLocalizations.of(context).brand, [
        subItem('VIEW_BRAND', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewBrand, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewBrandScreen()));
        }),
        subItem('CREATE_BRAND', Icons.add_box_outlined, AppLocalizations.of(context).addBrand, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddBrandScreen()));
        }),
      ]),
      // Category
      section(Icons.category, AppLocalizations.of(context).productCategory, [
        subItem('VIEW_CATEGORY', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewProductCategory, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewProductCategoryScreen()));
        }),
        subItem('CREATE_CATEGORY', Icons.add_box_outlined, AppLocalizations.of(context).addProductCategory, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddProductCategoryScreen()));
        }),
      ]),
      // Product
      section(Icons.card_giftcard_rounded, AppLocalizations.of(context).product, [
        subItem('VIEW_PRODUCT', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewProduct, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewProductScreen()));
        }),
        subItem('CREATE_PRODUCT', Icons.add_box_outlined, AppLocalizations.of(context).addProduct, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddProductScreen()));
        }),
      ]),
      // Payment Type
      section(Icons.credit_card_rounded, AppLocalizations.of(context).paymentType, [
        subItem('VIEW_PAYMENT_TYPE', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewPaymentType, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewPaymentTypeScreen()));
        }),
        subItem('CREATE_PAYMENT_TYPE', Icons.add_box_outlined, AppLocalizations.of(context).addPaymentType, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddPaymentTypeScreen()));
        }),
      ]),
      // Purchase
      section(Icons.production_quantity_limits, AppLocalizations.of(context).purchase, [
        subItem('VIEW_PURCHASE', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewPurchase, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewPurchaseScreen()));
        }),
        subItem('CREATE_PURCHASE', Icons.add_box_outlined, AppLocalizations.of(context).addPurchase, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddPurchaseScreen()));
        }),
      ]),
      //Purchase return
      section(Icons.production_quantity_limits, AppLocalizations.of(context).purchaseReturns, [
        subItem('VIEW_PURCHASE', Icons.assignment_return_outlined, AppLocalizations.of(context).purchaseReturnList, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewPurchaseReturnScreen()));
        }),
        subItem('CREATE_PURCHASE', Icons.add_box_outlined, AppLocalizations.of(context).addPurchaseReturn, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddPurchaseReturnScreen()));
        }),
      ]),
      // Sale
      section(Icons.attach_money_rounded, AppLocalizations.of(context).sale, [
        subItem('VIEW_SALE', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewSale, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewSaleScreen()));
        }),
        subItem('CREATE_SALE', Icons.add_box_outlined, AppLocalizations.of(context).addSale, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddSaleScreen()));
        }),
      ]),
      // Sale Return
      section(Icons.attach_money_rounded, AppLocalizations.of(context).saleReturn, [
        subItem('VIEW_SALE', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewSaleReturn, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewSaleReturnScreen()));
        }),
        subItem('CREATE_SALE', Icons.add_box_outlined, AppLocalizations.of(context).addSaleReturn, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddSaleReturnScreen()));
        }),
      ]),
      // WeightLess
      section(Icons.balance_rounded, AppLocalizations.of(context).weightLess, [
        subItem('VIEW_WEIGHT_LESS', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewWeightLess, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewWeightLessScreen()));
        }),
        subItem('CREATE_WEIGHT_LESS', Icons.add_box_outlined, AppLocalizations.of(context).addWeightLess, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddWeightLessScreen()));
        }),
      ]),
      // WeightWastage
      section(Icons.balance_rounded, AppLocalizations.of(context).weightWastage, [
        subItem('VIEW_WEIGHT_WASTAGE', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewWeightWastage, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewWeightWastageScreen()));
        }),
        subItem('CREATE_WEIGHT_WASTAGE', Icons.add_box_outlined, AppLocalizations.of(context).addWeightWastage, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddWeightWastageScreen()));
        }),
      ]),
      // Stock Adjustment
      section(Icons.tune_rounded, AppLocalizations.of(context).stockAdjustment, [
        subItem('VIEW_STOCK', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewStockAdjustments, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewStockAdjustmentScreen()));
        }),
        subItem('CREATE_STOCK', Icons.add_box_outlined, AppLocalizations.of(context).addStockAdjustment, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddStockAdjustmentScreen()));
        }),
      ]),
      // Stock Transfer — premium
      section(Icons.local_shipping_rounded, AppLocalizations.of(context).stockTransfer, [
        premiumItem('VIEW_STOCK', Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewStockTransfers, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewStockTransferScreen()));
        }),
        premiumItem('CREATE_STOCK', Icons.add_box_outlined, AppLocalizations.of(context).addStockTransfer, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddStockTransferScreen()));
        }),
      ]),
      // Tax Rate
      section(Icons.percent_rounded, AppLocalizations.of(context).taxRate, [
        unGatedItem(Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewTaxRates, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewTaxRateScreen()));
        }),
        unGatedItem(Icons.add_box_outlined, AppLocalizations.of(context).addTaxRate, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddTaxRateScreen()));
        }),
      ]),
      // Coupon — premium
      section(Icons.local_offer_rounded, AppLocalizations.of(context).coupon, [
        unGatedItem(Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewCoupons, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewCouponScreen()));
        }),
        DrawerSubMenuItem(
          icon: Icons.add_box_outlined,
          title: AppLocalizations.of(context).addCoupon,
          trailing: isPro ? null : const Icon(Icons.lock_rounded, size: 14, color: color.primaryColor),
          onTap: () => isPro
              ? Navigator.push(context, AppPageRoute(builder: (_) => const AddCouponScreen()))
              : PremiumGate.showPaywall(context),
        ),
      ]),
      // Payment Collection
      section(Icons.payments_rounded, AppLocalizations.of(context).paymentCollection, [
        unGatedItem(Icons.remove_red_eye_outlined, AppLocalizations.of(context).viewCollections, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const ViewPaymentCollectionScreen()));
        }),
        unGatedItem(Icons.add_box_outlined, AppLocalizations.of(context).addCollection, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const AddPaymentCollectionScreen()));
        }),
      ]),
      // Trash
      section(Icons.delete_outline_rounded, AppLocalizations.of(context).trash, [
        unGatedItem(Icons.restore_from_trash_outlined, AppLocalizations.of(context).deletedRecords, () {
          Navigator.push(context, AppPageRoute(builder: (_) => const TrashScreen()));
        }),
      ]),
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
          backgroundColor: color.backgroundColor,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 100),
            children: drawerItems,
          ),
        ),
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppGradients.page),
          child: _constrainedBody(context),
        ),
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

        return mainContent;
      },
    );
  }

}