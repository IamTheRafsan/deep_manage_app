import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Bloc/Authentication/AuthBloc.dart';
import 'package:deep_manage_app/Bloc/Authentication/AuthEvent.dart';
import 'package:deep_manage_app/Component/DrawerTiles/CustomExpensionTile.dart';
import 'package:deep_manage_app/Styles/Color.dart';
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
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Styles/AppText.dart';
import '../../View/Authentication/LoginScreen.dart';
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

class GlobalScaffold extends StatelessWidget{
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final bool showNavBar;

  GlobalScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.showBackButton = true,
    this.onBackPressed,
    this.showNavBar = true
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: color.backgroundColor,
      appBar: CustomAppBar(
        title: title,
        actions: actions,
        showBackButton: showBackButton,
        onBackPressed: onBackPressed,
      ),
      endDrawer: Drawer(
        backgroundColor: color.backgroundColor,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              height: 150,
              padding: const EdgeInsets.only(left: 16, bottom: 14),
              alignment: Alignment.bottomLeft,
              decoration: BoxDecoration(
                color: color.primaryColor,
              ),
              child: Text(AppLocalizations.of(context).menu,
                style: AppText.HeadingTextWhite(),
              ),
            ),
            // Report
            DrawerExpansionTile(
              icon: Icons.bar_chart_rounded,
              title: AppLocalizations.of(context).reports,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).purchaseReports,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PurchaseReport(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).saleReports,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SaleReportScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).supplierReports,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SupplierReportScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).customerReports,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CustomerReportScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).expenseReports,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ExpenseReport(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).profitLossReports,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProfitLossReportScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).stockReports,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StockReportScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).deadStockReports,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DeadStockReportScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).stockLedger,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StockLedgerScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),


            //Role
            DrawerExpansionTile(
              icon: Icons.security_update_good_outlined,
              title: AppLocalizations.of(context).role,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewRole,
                  onTap: (){
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ViewRoleScreen(),
                      ),
                    );
                  }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addRole,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddRoleScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //User
            DrawerExpansionTile(
              icon: Icons.person_sharp,
              title: AppLocalizations.of(context).user,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewUser,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewUserScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addUser,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddUserScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Warehouse
            DrawerExpansionTile(
              icon: Icons.warehouse,
              title: AppLocalizations.of(context).warehouse,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewWarehouse,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewWarehouseScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addWarehouse,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddWarehouseScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Outlet
            DrawerExpansionTile(
              icon: Icons.shopping_basket_rounded,
              title: AppLocalizations.of(context).outlet,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewOutlet,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewOutletScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addOutlet,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddOutletScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Expense
            DrawerExpansionTile(
              icon: Icons.money_rounded,
              title: AppLocalizations.of(context).expense,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewExpense,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewExpenseScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addExpense,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddExpenseScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Expense Category
            DrawerExpansionTile(
              icon: Icons.category_rounded,
              title: AppLocalizations.of(context).expenseCategory,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewExpenseCategory,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewExpenseCategoryScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addExpenseCategory,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddExpenseCategoryScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Deposit
            DrawerExpansionTile(
              icon: Icons.credit_card_sharp,
              title: AppLocalizations.of(context).deposit,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewDeposit,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewDepositScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addDeposit,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddDepositScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Deposit Category
            DrawerExpansionTile(
              icon: Icons.category_rounded,
              title: AppLocalizations.of(context).depositCategory,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewDepositCategory,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewDepositCategoryScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addDepositCategory,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddDepositCategoryScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Brand
            DrawerExpansionTile(
              icon: Icons.branding_watermark_rounded,
              title: AppLocalizations.of(context).brand,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewBrand,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewBrandScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addBrand,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddBrandScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Category
            DrawerExpansionTile(
              icon: Icons.category,
              title: AppLocalizations.of(context).productCategory,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewProductCategory,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewProductCategoryScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addProductCategory,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddProductCategoryScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Product
            DrawerExpansionTile(
              icon: Icons.card_giftcard_rounded,
              title: AppLocalizations.of(context).product,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewProduct,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewProductScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addProduct,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddProductScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Payment Type
            DrawerExpansionTile(
              icon: Icons.credit_card_rounded,
              title: AppLocalizations.of(context).paymentType,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewPaymentType,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewPaymentTypeScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addPaymentType,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddPaymentTypeScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Purchase
            DrawerExpansionTile(
              icon: Icons.attach_money_rounded,
              title: AppLocalizations.of(context).purchase,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewPurchase,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewPurchaseScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addPurchase,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddPurchaseScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.assignment_return_outlined,
                    title: AppLocalizations.of(context).purchaseReturnList,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewPurchaseReturnScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addPurchaseReturn,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddPurchaseReturnScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Sale
            DrawerExpansionTile(
              icon: Icons.attach_money_rounded,
              title: AppLocalizations.of(context).sale,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewSale,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewSaleScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addSale,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddSaleScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Sale Return
            DrawerExpansionTile(
              icon: Icons.attach_money_rounded,
              title: AppLocalizations.of(context).saleReturn,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewSaleReturn,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewSaleReturnScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addSaleReturn,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddSaleReturnScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //WeightLess
            DrawerExpansionTile(
              icon: Icons.balance_rounded,
              title: AppLocalizations.of(context).weightLess,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewWeightLess,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewWeightLessScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addWeightLess,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddWeightLessScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //WeightWastage
            DrawerExpansionTile(
              icon: Icons.balance_rounded,
              title: AppLocalizations.of(context).weightWastage,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewWeightWastage,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewWeightWastageScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addWeightWastage,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddWeightWastageScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Tax Rate
            DrawerExpansionTile(
              icon: Icons.percent_rounded,
              title: AppLocalizations.of(context).taxRate,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewTaxRates,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewTaxRateScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addTaxRate,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddTaxRateScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Coupon
            DrawerExpansionTile(
              icon: Icons.local_offer_rounded,
              title: AppLocalizations.of(context).coupon,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewCoupons,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewCouponScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addCoupon,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddCouponScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Payment Collection
            DrawerExpansionTile(
              icon: Icons.payments_rounded,
              title: AppLocalizations.of(context).paymentCollection,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewCollections,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewPaymentCollectionScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addCollection,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddPaymentCollectionScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Stock Adjustment
            DrawerExpansionTile(
              icon: Icons.tune_rounded,
              title: AppLocalizations.of(context).stockAdjustment,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewStockAdjustments,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewStockAdjustmentScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addStockAdjustment,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddStockAdjustmentScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Stock Transfer
            DrawerExpansionTile(
              icon: Icons.local_shipping_rounded,
              title: AppLocalizations.of(context).stockTransfer,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.remove_red_eye_outlined,
                    title: AppLocalizations.of(context).viewStockTransfers,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewStockTransferScreen(),
                        ),
                      );
                    }
                ),
                DrawerSubMenuItem(
                    icon: Icons.add_box_outlined,
                    title: AppLocalizations.of(context).addStockTransfer,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddStockTransferScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),

            //Trash
            DrawerExpansionTile(
              icon: Icons.delete_outline_rounded,
              title: AppLocalizations.of(context).trash,
              children: [
                DrawerSubMenuItem(
                    icon: Icons.restore_from_trash_outlined,
                    title: AppLocalizations.of(context).deletedRecords,
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TrashScreen(),
                        ),
                      );
                    }
                ),
              ],
            ),
          ],
        ),
      ),
      body: _constrainedBody(context),
      bottomNavigationBar:
          showNavBar ? const AppBottomBar(popToRoot: true) : null,
    );
  }

  // On wide screens (web/desktop) keep content centered within a readable
  // max width instead of stretching forms and lists edge-to-edge. Phones and
  // tablets keep the full-bleed layout.
  Widget _constrainedBody(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    if (width <= 900) {
      return body;
    }
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: body,
      ),
    );
  }

}