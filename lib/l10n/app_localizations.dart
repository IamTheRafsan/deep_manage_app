import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
  ];

  /// No description provided for @activityLog.
  ///
  /// In en, this message translates to:
  /// **'Activity History'**
  String get activityLog;

  /// No description provided for @addBrand.
  ///
  /// In en, this message translates to:
  /// **'Add Brand'**
  String get addBrand;

  /// No description provided for @addCollection.
  ///
  /// In en, this message translates to:
  /// **'Add Collection'**
  String get addCollection;

  /// No description provided for @addCoupon.
  ///
  /// In en, this message translates to:
  /// **'Add Coupon'**
  String get addCoupon;

  /// No description provided for @addDeposit.
  ///
  /// In en, this message translates to:
  /// **'Add Deposit'**
  String get addDeposit;

  /// No description provided for @addDepositCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Deposit Category'**
  String get addDepositCategory;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpense;

  /// No description provided for @addExpenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Expense Category'**
  String get addExpenseCategory;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get addItem;

  /// No description provided for @addNewBrand.
  ///
  /// In en, this message translates to:
  /// **'Add New Brand'**
  String get addNewBrand;

  /// No description provided for @addNewDeposit.
  ///
  /// In en, this message translates to:
  /// **'Add New Deposit'**
  String get addNewDeposit;

  /// No description provided for @addNewExpense.
  ///
  /// In en, this message translates to:
  /// **'Add New Expense'**
  String get addNewExpense;

  /// No description provided for @addNewOutlet.
  ///
  /// In en, this message translates to:
  /// **'Add New Branch'**
  String get addNewOutlet;

  /// No description provided for @addNewPaymentType.
  ///
  /// In en, this message translates to:
  /// **'Add New Payment Method'**
  String get addNewPaymentType;

  /// No description provided for @addNewProduct.
  ///
  /// In en, this message translates to:
  /// **'Add New Product'**
  String get addNewProduct;

  /// No description provided for @addNewUser.
  ///
  /// In en, this message translates to:
  /// **'Add New User'**
  String get addNewUser;

  /// No description provided for @addNewWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Add New Warehouse'**
  String get addNewWarehouse;

  /// No description provided for @addOutlet.
  ///
  /// In en, this message translates to:
  /// **'Add Branch'**
  String get addOutlet;

  /// No description provided for @addPaymentCollection.
  ///
  /// In en, this message translates to:
  /// **'Add Payment Collection'**
  String get addPaymentCollection;

  /// No description provided for @addPaymentType.
  ///
  /// In en, this message translates to:
  /// **'Add Payment Method'**
  String get addPaymentType;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add Product'**
  String get addProduct;

  /// No description provided for @addProductCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Product Category'**
  String get addProductCategory;

  /// No description provided for @addPurchase.
  ///
  /// In en, this message translates to:
  /// **'Add Purchase'**
  String get addPurchase;

  /// No description provided for @addPurchaseReturn.
  ///
  /// In en, this message translates to:
  /// **'Add Purchase Return'**
  String get addPurchaseReturn;

  /// No description provided for @addRole.
  ///
  /// In en, this message translates to:
  /// **'Add Role'**
  String get addRole;

  /// No description provided for @addSale.
  ///
  /// In en, this message translates to:
  /// **'Add Sale'**
  String get addSale;

  /// No description provided for @addSaleReturn.
  ///
  /// In en, this message translates to:
  /// **'Add Sales Return'**
  String get addSaleReturn;

  /// No description provided for @addStockAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Add Stock Correction'**
  String get addStockAdjustment;

  /// No description provided for @addStockTransfer.
  ///
  /// In en, this message translates to:
  /// **'Add Stock Move'**
  String get addStockTransfer;

  /// No description provided for @addTaxRate.
  ///
  /// In en, this message translates to:
  /// **'Add Tax Rate'**
  String get addTaxRate;

  /// No description provided for @addUser.
  ///
  /// In en, this message translates to:
  /// **'Add User'**
  String get addUser;

  /// No description provided for @addWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Add Warehouse'**
  String get addWarehouse;

  /// No description provided for @addWeightLess.
  ///
  /// In en, this message translates to:
  /// **'Add Weight Less'**
  String get addWeightLess;

  /// No description provided for @addWeightWastage.
  ///
  /// In en, this message translates to:
  /// **'Add Weight Wastage'**
  String get addWeightWastage;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @address2.
  ///
  /// In en, this message translates to:
  /// **'Address *'**
  String get address2;

  /// No description provided for @addressInformation.
  ///
  /// In en, this message translates to:
  /// **'Address Information'**
  String get addressInformation;

  /// No description provided for @adjustedBy.
  ///
  /// In en, this message translates to:
  /// **'Changed By'**
  String get adjustedBy;

  /// No description provided for @adjustmentItems.
  ///
  /// In en, this message translates to:
  /// **'Items to Correct'**
  String get adjustmentItems;

  /// No description provided for @adjustmentType.
  ///
  /// In en, this message translates to:
  /// **'Correction Type'**
  String get adjustmentType;

  /// No description provided for @adjustmentType2.
  ///
  /// In en, this message translates to:
  /// **'Correction Type *'**
  String get adjustmentType2;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get allCategories;

  /// No description provided for @allOutlets.
  ///
  /// In en, this message translates to:
  /// **'All Branches'**
  String get allOutlets;

  /// No description provided for @allPermissionsCombined.
  ///
  /// In en, this message translates to:
  /// **'All Permissions'**
  String get allPermissionsCombined;

  /// No description provided for @allStatus.
  ///
  /// In en, this message translates to:
  /// **'All Status'**
  String get allStatus;

  /// No description provided for @allWarehouses.
  ///
  /// In en, this message translates to:
  /// **'All Warehouses'**
  String get allWarehouses;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @amount2.
  ///
  /// In en, this message translates to:
  /// **'Amount *'**
  String get amount2;

  /// No description provided for @areYouSureYouWantToDeleteThisPurchaseReturn.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this purchase return?'**
  String get areYouSureYouWantToDeleteThisPurchaseReturn;

  /// No description provided for @areYouSureYouWantToDeleteThisWeightLossRecord.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this weight loss record? '**
  String get areYouSureYouWantToDeleteThisWeightLossRecord;

  /// No description provided for @areYouSureYouWantToDeleteThisWeightWastageRecord.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this weight wastage record? '**
  String get areYouSureYouWantToDeleteThisWeightWastageRecord;

  /// No description provided for @areYouSureYouWantToLogout.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get areYouSureYouWantToLogout;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get area;

  /// No description provided for @area2.
  ///
  /// In en, this message translates to:
  /// **'Area *'**
  String get area2;

  /// No description provided for @assignedUser.
  ///
  /// In en, this message translates to:
  /// **'Assigned User'**
  String get assignedUser;

  /// No description provided for @assignedUserOptional.
  ///
  /// In en, this message translates to:
  /// **'Assigned User (Optional)'**
  String get assignedUserOptional;

  /// No description provided for @assignedWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Assigned Warehouse'**
  String get assignedWarehouse;

  /// No description provided for @atLeast6CharactersLong.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters long'**
  String get atLeast6CharactersLong;

  /// No description provided for @auditInformation.
  ///
  /// In en, this message translates to:
  /// **'Record Details'**
  String get auditInformation;

  /// No description provided for @averageExpense.
  ///
  /// In en, this message translates to:
  /// **'Average Spending'**
  String get averageExpense;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @barcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get barcode;

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brand;

  /// No description provided for @brandCode.
  ///
  /// In en, this message translates to:
  /// **'Brand Code'**
  String get brandCode;

  /// No description provided for @brandCode2.
  ///
  /// In en, this message translates to:
  /// **'Brand Code *'**
  String get brandCode2;

  /// No description provided for @brandCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Brand Created Successfully!'**
  String get brandCreatedSuccessfully;

  /// No description provided for @brandDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Brand Deleted Successfully!'**
  String get brandDeletedSuccessfully;

  /// No description provided for @brandDetails.
  ///
  /// In en, this message translates to:
  /// **'Brand Details'**
  String get brandDetails;

  /// No description provided for @brandInformation.
  ///
  /// In en, this message translates to:
  /// **'Brand Information'**
  String get brandInformation;

  /// No description provided for @brandName.
  ///
  /// In en, this message translates to:
  /// **'Brand Name *'**
  String get brandName;

  /// No description provided for @brandUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Brand Updated Successfully'**
  String get brandUpdatedSuccessfully;

  /// No description provided for @brandUpdatedSuccessfully2.
  ///
  /// In en, this message translates to:
  /// **'Brand Updated Successfully!'**
  String get brandUpdatedSuccessfully2;

  /// No description provided for @brandCodeCannotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Brand code cannot be empty'**
  String get brandCodeCannotBeEmpty;

  /// No description provided for @brands.
  ///
  /// In en, this message translates to:
  /// **'Brands'**
  String get brands;

  /// No description provided for @businessDashboard.
  ///
  /// In en, this message translates to:
  /// **'Shop Dashboard'**
  String get businessDashboard;

  /// No description provided for @cogs.
  ///
  /// In en, this message translates to:
  /// **'Cost of Sold Products'**
  String get cogs;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cartDiscount.
  ///
  /// In en, this message translates to:
  /// **'Cart Discount %'**
  String get cartDiscount;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @category2.
  ///
  /// In en, this message translates to:
  /// **'Category *'**
  String get category2;

  /// No description provided for @categoryCode.
  ///
  /// In en, this message translates to:
  /// **'Category Code'**
  String get categoryCode;

  /// No description provided for @categoryCode2.
  ///
  /// In en, this message translates to:
  /// **'Category Code *'**
  String get categoryCode2;

  /// No description provided for @categoryInformation.
  ///
  /// In en, this message translates to:
  /// **'Category Information'**
  String get categoryInformation;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category Name *'**
  String get categoryName;

  /// No description provided for @categoryCodeCannotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Category code cannot be empty'**
  String get categoryCodeCannotBeEmpty;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @changeYourAccountPassword.
  ///
  /// In en, this message translates to:
  /// **'Change your account password'**
  String get changeYourAccountPassword;

  /// No description provided for @checkForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get checkForUpdates;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @city2.
  ///
  /// In en, this message translates to:
  /// **'City *'**
  String get city2;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @stockOverview.
  ///
  /// In en, this message translates to:
  /// **'Stock Summary'**
  String get stockOverview;

  /// No description provided for @retailValue.
  ///
  /// In en, this message translates to:
  /// **'Stock Selling Value'**
  String get retailValue;

  /// No description provided for @costValue.
  ///
  /// In en, this message translates to:
  /// **'Stock Purchase Value'**
  String get costValue;

  /// No description provided for @purchased.
  ///
  /// In en, this message translates to:
  /// **'Purchased'**
  String get purchased;

  /// No description provided for @sold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get sold;

  /// No description provided for @returned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get returned;

  /// No description provided for @transferredIn.
  ///
  /// In en, this message translates to:
  /// **'Stock Received'**
  String get transferredIn;

  /// No description provided for @transferredOut.
  ///
  /// In en, this message translates to:
  /// **'Stock Sent'**
  String get transferredOut;

  /// No description provided for @positiveAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Stock Increased'**
  String get positiveAdjustment;

  /// No description provided for @negativeAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Stock Decreased'**
  String get negativeAdjustment;

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get inStock;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get lowStock;

  /// No description provided for @lowStockAlerts.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Alerts'**
  String get lowStockAlerts;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get outOfStock;

  /// No description provided for @collectionDate.
  ///
  /// In en, this message translates to:
  /// **'Payment Date'**
  String get collectionDate;

  /// No description provided for @collectionInformation.
  ///
  /// In en, this message translates to:
  /// **'Payment Details'**
  String get collectionInformation;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password *'**
  String get confirmNewPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password *'**
  String get confirmPassword;

  /// No description provided for @contactDetails.
  ///
  /// In en, this message translates to:
  /// **'Contact Details'**
  String get contactDetails;

  /// No description provided for @contactNumber.
  ///
  /// In en, this message translates to:
  /// **'Contact Number'**
  String get contactNumber;

  /// No description provided for @correction.
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get correction;

  /// No description provided for @costPrice.
  ///
  /// In en, this message translates to:
  /// **'Purchase Price'**
  String get costPrice;

  /// No description provided for @couldnTLoadActivityLog.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load activity history'**
  String get couldnTLoadActivityLog;

  /// No description provided for @couldnTLoadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load notifications'**
  String get couldnTLoadNotifications;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @country2.
  ///
  /// In en, this message translates to:
  /// **'Country *'**
  String get country2;

  /// No description provided for @coupon.
  ///
  /// In en, this message translates to:
  /// **'Coupon'**
  String get coupon;

  /// No description provided for @couponCode.
  ///
  /// In en, this message translates to:
  /// **'Coupon Code *'**
  String get couponCode;

  /// No description provided for @couponCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Coupon Created Successfully!'**
  String get couponCreatedSuccessfully;

  /// No description provided for @couponInformation.
  ///
  /// In en, this message translates to:
  /// **'Coupon Information'**
  String get couponInformation;

  /// No description provided for @coupons.
  ///
  /// In en, this message translates to:
  /// **'Coupons'**
  String get coupons;

  /// No description provided for @createNewRole.
  ///
  /// In en, this message translates to:
  /// **'Create New Role'**
  String get createNewRole;

  /// No description provided for @createYourFirstBrandToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Create your first brand to get started'**
  String get createYourFirstBrandToGetStarted;

  /// No description provided for @createYourFirstCouponToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Create your first coupon to get started'**
  String get createYourFirstCouponToGetStarted;

  /// No description provided for @createYourFirstExpenseCategoryToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Create your first expense category to get started'**
  String get createYourFirstExpenseCategoryToGetStarted;

  /// No description provided for @createYourFirstExpenseToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Create your first expense to get started'**
  String get createYourFirstExpenseToGetStarted;

  /// No description provided for @createYourFirstRoleToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Create your first role to get started'**
  String get createYourFirstRoleToGetStarted;

  /// No description provided for @createYourFirstTaxRateToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Create your first tax rate to get started'**
  String get createYourFirstTaxRateToGetStarted;

  /// No description provided for @createYourFirstUserToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Create your first user to get started'**
  String get createYourFirstUserToGetStarted;

  /// No description provided for @createdBy.
  ///
  /// In en, this message translates to:
  /// **'Created By'**
  String get createdBy;

  /// No description provided for @createdDate.
  ///
  /// In en, this message translates to:
  /// **'Created Date'**
  String get createdDate;

  /// No description provided for @currencySymbol.
  ///
  /// In en, this message translates to:
  /// **'Currency Symbol'**
  String get currencySymbol;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password *'**
  String get currentPassword;

  /// No description provided for @currentStock.
  ///
  /// In en, this message translates to:
  /// **'Current Stock'**
  String get currentStock;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @customerDetails.
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get customerDetails;

  /// No description provided for @customerReports.
  ///
  /// In en, this message translates to:
  /// **'Customer Reports'**
  String get customerReports;

  /// No description provided for @customerSummary.
  ///
  /// In en, this message translates to:
  /// **'Customer Summary'**
  String get customerSummary;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'DELETED'**
  String get deleted;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @daysThresholdNoSales.
  ///
  /// In en, this message translates to:
  /// **'Days Without a Sale'**
  String get daysThresholdNoSales;

  /// No description provided for @deadStockReport.
  ///
  /// In en, this message translates to:
  /// **'Unsold Products Report'**
  String get deadStockReport;

  /// No description provided for @deadStockReports.
  ///
  /// In en, this message translates to:
  /// **'Unsold Products Reports'**
  String get deadStockReports;

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get decrease;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteReturn.
  ///
  /// In en, this message translates to:
  /// **'Delete Return'**
  String get deleteReturn;

  /// No description provided for @deleteWeightLoss.
  ///
  /// In en, this message translates to:
  /// **'Delete Weight Loss'**
  String get deleteWeightLoss;

  /// No description provided for @deleteWeightWastage.
  ///
  /// In en, this message translates to:
  /// **'Delete Weight Wastage'**
  String get deleteWeightWastage;

  /// No description provided for @deleted2.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get deleted2;

  /// No description provided for @deletedRecords.
  ///
  /// In en, this message translates to:
  /// **'Deleted Records'**
  String get deletedRecords;

  /// No description provided for @deposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get deposit;

  /// No description provided for @depositBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Deposit Details'**
  String get depositBreakdown;

  /// No description provided for @depositCategories.
  ///
  /// In en, this message translates to:
  /// **'Deposit Categories'**
  String get depositCategories;

  /// No description provided for @depositCategory.
  ///
  /// In en, this message translates to:
  /// **'Deposit Category'**
  String get depositCategory;

  /// No description provided for @depositCategoryCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Deposit Category Created Successfully!'**
  String get depositCategoryCreatedSuccessfully;

  /// No description provided for @depositCategoryDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Deposit Category Deleted Successfully!'**
  String get depositCategoryDeletedSuccessfully;

  /// No description provided for @depositCategoryDetails.
  ///
  /// In en, this message translates to:
  /// **'Deposit Category Details'**
  String get depositCategoryDetails;

  /// No description provided for @depositCategoryInformation.
  ///
  /// In en, this message translates to:
  /// **'Deposit Category Information'**
  String get depositCategoryInformation;

  /// No description provided for @depositCategoryUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Deposit Category Updated Successfully'**
  String get depositCategoryUpdatedSuccessfully;

  /// No description provided for @depositCategoryUpdatedSuccessfully2.
  ///
  /// In en, this message translates to:
  /// **'Deposit Category Updated Successfully!'**
  String get depositCategoryUpdatedSuccessfully2;

  /// No description provided for @depositCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Deposit Created Successfully!'**
  String get depositCreatedSuccessfully;

  /// No description provided for @depositDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Deposit Deleted Successfully!'**
  String get depositDeletedSuccessfully;

  /// No description provided for @depositDetails.
  ///
  /// In en, this message translates to:
  /// **'Deposit Details'**
  String get depositDetails;

  /// No description provided for @depositInformation.
  ///
  /// In en, this message translates to:
  /// **'Deposit Information'**
  String get depositInformation;

  /// No description provided for @depositName.
  ///
  /// In en, this message translates to:
  /// **'Deposit Name *'**
  String get depositName;

  /// No description provided for @depositUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Deposit Updated Successfully'**
  String get depositUpdatedSuccessfully;

  /// No description provided for @depositUpdatedSuccessfully2.
  ///
  /// In en, this message translates to:
  /// **'Deposit Updated Successfully!'**
  String get depositUpdatedSuccessfully2;

  /// No description provided for @deposits.
  ///
  /// In en, this message translates to:
  /// **'Deposits'**
  String get deposits;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @detailsSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary of Details'**
  String get detailsSummary;

  /// No description provided for @differentFromCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Different from current password'**
  String get differentFromCurrentPassword;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount %'**
  String get discount;

  /// No description provided for @discountAmount.
  ///
  /// In en, this message translates to:
  /// **'Discount Amount'**
  String get discountAmount;

  /// No description provided for @discountType.
  ///
  /// In en, this message translates to:
  /// **'Discount Type *'**
  String get discountType;

  /// No description provided for @discountValue.
  ///
  /// In en, this message translates to:
  /// **'Discount Value *'**
  String get discountValue;

  /// No description provided for @dueAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount Due'**
  String get dueAmount;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @email2.
  ///
  /// In en, this message translates to:
  /// **'Email *'**
  String get email2;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// No description provided for @enterRoleName.
  ///
  /// In en, this message translates to:
  /// **'Enter Role Name'**
  String get enterRoleName;

  /// No description provided for @enterFiltersToViewLedger.
  ///
  /// In en, this message translates to:
  /// **'Choose filters to view stock history'**
  String get enterFiltersToViewLedger;

  /// No description provided for @enterPurchaseReference.
  ///
  /// In en, this message translates to:
  /// **'Enter purchase reference'**
  String get enterPurchaseReference;

  /// No description provided for @enterReasonForAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Enter reason for adjustment'**
  String get enterReasonForAdjustment;

  /// No description provided for @enterReasonForWeightLoss.
  ///
  /// In en, this message translates to:
  /// **'Enter reason for weight loss'**
  String get enterReasonForWeightLoss;

  /// No description provided for @enterReasonForWeightWastage.
  ///
  /// In en, this message translates to:
  /// **'Enter reason for weight wastage'**
  String get enterReasonForWeightWastage;

  /// No description provided for @enterReference.
  ///
  /// In en, this message translates to:
  /// **'Enter reference'**
  String get enterReference;

  /// No description provided for @enterSaleReference.
  ///
  /// In en, this message translates to:
  /// **'Enter sale reference'**
  String get enterSaleReference;

  /// No description provided for @enterSaleReturnReference.
  ///
  /// In en, this message translates to:
  /// **'Enter sale return reference'**
  String get enterSaleReturnReference;

  /// No description provided for @enterWeightLossAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter weight loss amount'**
  String get enterWeightLossAmount;

  /// No description provided for @enterWeightWastageAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter weight wastage amount'**
  String get enterWeightWastageAmount;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @errorLoadingBrand.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Brand'**
  String get errorLoadingBrand;

  /// No description provided for @errorLoadingBrands.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Brands'**
  String get errorLoadingBrands;

  /// No description provided for @errorLoadingCategories.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Categories'**
  String get errorLoadingCategories;

  /// No description provided for @errorLoadingCategory.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Category'**
  String get errorLoadingCategory;

  /// No description provided for @errorLoadingCoupons.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Coupons'**
  String get errorLoadingCoupons;

  /// No description provided for @errorLoadingDeposit.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Deposit'**
  String get errorLoadingDeposit;

  /// No description provided for @errorLoadingDeposits.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Deposits'**
  String get errorLoadingDeposits;

  /// No description provided for @errorLoadingExpense.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Expense'**
  String get errorLoadingExpense;

  /// No description provided for @errorLoadingExpenses.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Expenses'**
  String get errorLoadingExpenses;

  /// No description provided for @errorLoadingOutlet.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Branch'**
  String get errorLoadingOutlet;

  /// No description provided for @errorLoadingOutlets.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Branches'**
  String get errorLoadingOutlets;

  /// No description provided for @errorLoadingPaymentCollections.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Payment Collections'**
  String get errorLoadingPaymentCollections;

  /// No description provided for @errorLoadingPaymentType.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Payment Method'**
  String get errorLoadingPaymentType;

  /// No description provided for @errorLoadingPaymentTypes.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Payment Methods'**
  String get errorLoadingPaymentTypes;

  /// No description provided for @errorLoadingProduct.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Product'**
  String get errorLoadingProduct;

  /// No description provided for @errorLoadingProducts.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Products'**
  String get errorLoadingProducts;

  /// No description provided for @errorLoadingPurchase.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Purchase'**
  String get errorLoadingPurchase;

  /// No description provided for @errorLoadingPurchases.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Purchases'**
  String get errorLoadingPurchases;

  /// No description provided for @errorLoadingRoles.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Roles'**
  String get errorLoadingRoles;

  /// No description provided for @errorLoadingSale.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Sale'**
  String get errorLoadingSale;

  /// No description provided for @errorLoadingSales.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Sales'**
  String get errorLoadingSales;

  /// No description provided for @errorLoadingStockAdjustments.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load stock corrections. Please try again.'**
  String get errorLoadingStockAdjustments;

  /// No description provided for @errorLoadingStockTransfers.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load stock transfers. Please try again.'**
  String get errorLoadingStockTransfers;

  /// No description provided for @errorLoadingTaxRates.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Tax Rates'**
  String get errorLoadingTaxRates;

  /// No description provided for @errorLoadingUser.
  ///
  /// In en, this message translates to:
  /// **'Error Loading User'**
  String get errorLoadingUser;

  /// No description provided for @errorLoadingUsers.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Users'**
  String get errorLoadingUsers;

  /// No description provided for @errorLoadingWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Warehouse'**
  String get errorLoadingWarehouse;

  /// No description provided for @errorLoadingWarehouses.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Warehouses'**
  String get errorLoadingWarehouses;

  /// No description provided for @errorLoadingWeightLoss.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Weight Loss'**
  String get errorLoadingWeightLoss;

  /// No description provided for @errorLoadingWeightLossRecords.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Weight Loss Records'**
  String get errorLoadingWeightLossRecords;

  /// No description provided for @errorLoadingWeightWastage.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Weight Wastage'**
  String get errorLoadingWeightWastage;

  /// No description provided for @errorLoadingWeightWastageRecords.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Weight Wastage Records'**
  String get errorLoadingWeightWastageRecords;

  /// No description provided for @errorLoadingCustomers.
  ///
  /// In en, this message translates to:
  /// **'Error loading customers'**
  String get errorLoadingCustomers;

  /// No description provided for @errorLoadingOutlets2.
  ///
  /// In en, this message translates to:
  /// **'Error loading branches'**
  String get errorLoadingOutlets2;

  /// No description provided for @errorLoadingPaymentTypes2.
  ///
  /// In en, this message translates to:
  /// **'Error loading payment methods'**
  String get errorLoadingPaymentTypes2;

  /// No description provided for @errorLoadingProducts2.
  ///
  /// In en, this message translates to:
  /// **'Error loading products'**
  String get errorLoadingProducts2;

  /// No description provided for @errorLoadingPurchases2.
  ///
  /// In en, this message translates to:
  /// **'Error loading purchases'**
  String get errorLoadingPurchases2;

  /// No description provided for @errorLoadingSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Error loading suppliers'**
  String get errorLoadingSuppliers;

  /// No description provided for @errorLoadingWarehouses2.
  ///
  /// In en, this message translates to:
  /// **'Error loading warehouses'**
  String get errorLoadingWarehouses2;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @expenseBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Spending Details'**
  String get expenseBreakdown;

  /// No description provided for @expenseCategories.
  ///
  /// In en, this message translates to:
  /// **'Expense Categories'**
  String get expenseCategories;

  /// No description provided for @expenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Expense Category'**
  String get expenseCategory;

  /// No description provided for @expenseCategoryCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Expense Category Created Successfully!'**
  String get expenseCategoryCreatedSuccessfully;

  /// No description provided for @expenseCategoryDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Expense Category Deleted Successfully!'**
  String get expenseCategoryDeletedSuccessfully;

  /// No description provided for @expenseCategoryDetails.
  ///
  /// In en, this message translates to:
  /// **'Expense Category Details'**
  String get expenseCategoryDetails;

  /// No description provided for @expenseCategoryInformation.
  ///
  /// In en, this message translates to:
  /// **'Expense Category Information'**
  String get expenseCategoryInformation;

  /// No description provided for @expenseCategoryUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Expense Category Updated Successfully'**
  String get expenseCategoryUpdatedSuccessfully;

  /// No description provided for @expenseCategoryUpdatedSuccessfully2.
  ///
  /// In en, this message translates to:
  /// **'Expense Category Updated Successfully!'**
  String get expenseCategoryUpdatedSuccessfully2;

  /// No description provided for @expenseCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Expense Created Successfully!'**
  String get expenseCreatedSuccessfully;

  /// No description provided for @expenseDate.
  ///
  /// In en, this message translates to:
  /// **'Expense Date'**
  String get expenseDate;

  /// No description provided for @expenseDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Expense Deleted Successfully!'**
  String get expenseDeletedSuccessfully;

  /// No description provided for @expenseDetails.
  ///
  /// In en, this message translates to:
  /// **'Expense Details'**
  String get expenseDetails;

  /// No description provided for @expenseInformation.
  ///
  /// In en, this message translates to:
  /// **'Expense Information'**
  String get expenseInformation;

  /// No description provided for @expenseName.
  ///
  /// In en, this message translates to:
  /// **'Expense Name *'**
  String get expenseName;

  /// No description provided for @expenseReports.
  ///
  /// In en, this message translates to:
  /// **'Expense Reports'**
  String get expenseReports;

  /// No description provided for @expenseSummary.
  ///
  /// In en, this message translates to:
  /// **'Spending Summary'**
  String get expenseSummary;

  /// No description provided for @expenseUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Expense Updated Successfully'**
  String get expenseUpdatedSuccessfully;

  /// No description provided for @expenseUpdatedSuccessfully2.
  ///
  /// In en, this message translates to:
  /// **'Expense Updated Successfully!'**
  String get expenseUpdatedSuccessfully2;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @expiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get expiryDate;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @failedToLoadBrands.
  ///
  /// In en, this message translates to:
  /// **'Failed to load brands'**
  String get failedToLoadBrands;

  /// No description provided for @failedToLoadCategories.
  ///
  /// In en, this message translates to:
  /// **'Failed to load categories'**
  String get failedToLoadCategories;

  /// No description provided for @failedToLoadCategoriesPleaseCheckYourConnectionAndTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Failed to load categories. Please check your connection and try again.'**
  String get failedToLoadCategoriesPleaseCheckYourConnectionAndTryAgain;

  /// No description provided for @failedToLoadRoles.
  ///
  /// In en, this message translates to:
  /// **'Failed to load roles'**
  String get failedToLoadRoles;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @filterReports.
  ///
  /// In en, this message translates to:
  /// **'Filter Reports'**
  String get filterReports;

  /// No description provided for @financialSummary.
  ///
  /// In en, this message translates to:
  /// **'Income and Expense Summary'**
  String get financialSummary;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First Name *'**
  String get firstName;

  /// No description provided for @fixedAmount.
  ///
  /// In en, this message translates to:
  /// **'Fixed Amount'**
  String get fixedAmount;

  /// No description provided for @fromDate.
  ///
  /// In en, this message translates to:
  /// **'From Date'**
  String get fromDate;

  /// No description provided for @fromWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Source Warehouse'**
  String get fromWarehouse;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @gender2.
  ///
  /// In en, this message translates to:
  /// **'Gender *'**
  String get gender2;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get goBack;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon!'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening!'**
  String get goodEvening;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning!'**
  String get goodMorning;

  /// No description provided for @grossProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit Before Expenses'**
  String get grossProfit;

  /// No description provided for @grossQuantity.
  ///
  /// In en, this message translates to:
  /// **'Total Quantity'**
  String get grossQuantity;

  /// No description provided for @grossPurchaseCost.
  ///
  /// In en, this message translates to:
  /// **'Total Purchase Cost'**
  String get grossPurchaseCost;

  /// No description provided for @grossRevenue.
  ///
  /// In en, this message translates to:
  /// **'Total Sales'**
  String get grossRevenue;

  /// No description provided for @highestExpense.
  ///
  /// In en, this message translates to:
  /// **'Highest Spending'**
  String get highestExpense;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @imageUploadedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Image Uploaded Successfully'**
  String get imageUploadedSuccessfully;

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get increase;

  /// No description provided for @info.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get info;

  /// No description provided for @inventoryManagement.
  ///
  /// In en, this message translates to:
  /// **'Stock Management'**
  String get inventoryManagement;

  /// No description provided for @inventoryManagementApp.
  ///
  /// In en, this message translates to:
  /// **'Shop Management App'**
  String get inventoryManagementApp;

  /// No description provided for @inventoryStatus.
  ///
  /// In en, this message translates to:
  /// **'Stock Status'**
  String get inventoryStatus;

  /// No description provided for @itemReasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Reason (Optional)'**
  String get itemReasonOptional;

  /// No description provided for @itemTotal.
  ///
  /// In en, this message translates to:
  /// **'Item Total:'**
  String get itemTotal;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name *'**
  String get lastName;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last Updated'**
  String get lastUpdated;

  /// No description provided for @lastUpdatedBy.
  ///
  /// In en, this message translates to:
  /// **'Last Changed By'**
  String get lastUpdatedBy;

  /// No description provided for @loadingBrandData.
  ///
  /// In en, this message translates to:
  /// **'Loading brand data...'**
  String get loadingBrandData;

  /// No description provided for @loadingBrands.
  ///
  /// In en, this message translates to:
  /// **'Loading brands...'**
  String get loadingBrands;

  /// No description provided for @loadingCategories.
  ///
  /// In en, this message translates to:
  /// **'Loading categories...'**
  String get loadingCategories;

  /// No description provided for @loadingCategoryData.
  ///
  /// In en, this message translates to:
  /// **'Loading category data...'**
  String get loadingCategoryData;

  /// No description provided for @loadingDepositData.
  ///
  /// In en, this message translates to:
  /// **'Loading deposit data...'**
  String get loadingDepositData;

  /// No description provided for @loadingExpenseCategories.
  ///
  /// In en, this message translates to:
  /// **'Loading expense categories...'**
  String get loadingExpenseCategories;

  /// No description provided for @loadingExpenseData.
  ///
  /// In en, this message translates to:
  /// **'Loading expense data...'**
  String get loadingExpenseData;

  /// No description provided for @loadingPaymentTypeData.
  ///
  /// In en, this message translates to:
  /// **'Loading payment method data...'**
  String get loadingPaymentTypeData;

  /// No description provided for @loadingProductData.
  ///
  /// In en, this message translates to:
  /// **'Loading product data...'**
  String get loadingProductData;

  /// No description provided for @loadingRoleData.
  ///
  /// In en, this message translates to:
  /// **'Loading role data...'**
  String get loadingRoleData;

  /// No description provided for @loadingSaleItems.
  ///
  /// In en, this message translates to:
  /// **'Loading sale items...'**
  String get loadingSaleItems;

  /// No description provided for @loadingUserData.
  ///
  /// In en, this message translates to:
  /// **'Loading user data...'**
  String get loadingUserData;

  /// No description provided for @loadingWarehouseData.
  ///
  /// In en, this message translates to:
  /// **'Loading warehouse data...'**
  String get loadingWarehouseData;

  /// No description provided for @loadingYourPermissions.
  ///
  /// In en, this message translates to:
  /// **'Loading your access settings...'**
  String get loadingYourPermissions;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @locationInformation.
  ///
  /// In en, this message translates to:
  /// **'Location Information'**
  String get locationInformation;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @loginFailedPleaseEnterCorrectEmailAndPassword.
  ///
  /// In en, this message translates to:
  /// **'Login Failed: Please enter correct Email and Password'**
  String get loginFailedPleaseEnterCorrectEmailAndPassword;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @lowestExpense.
  ///
  /// In en, this message translates to:
  /// **'Lowest Spending'**
  String get lowestExpense;

  /// No description provided for @maxUses.
  ///
  /// In en, this message translates to:
  /// **'Max Uses'**
  String get maxUses;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @minimumLevel.
  ///
  /// In en, this message translates to:
  /// **'Minimum Stock Level'**
  String get minimumLevel;

  /// No description provided for @mobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobile;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number *'**
  String get mobileNumber;

  /// No description provided for @monthlyProfit.
  ///
  /// In en, this message translates to:
  /// **'Monthly Profit'**
  String get monthlyProfit;

  /// No description provided for @monthlySales.
  ///
  /// In en, this message translates to:
  /// **'Monthly Sales'**
  String get monthlySales;

  /// No description provided for @myPermissions.
  ///
  /// In en, this message translates to:
  /// **'My Permissions'**
  String get myPermissions;

  /// No description provided for @myRoles.
  ///
  /// In en, this message translates to:
  /// **'My Roles'**
  String get myRoles;

  /// No description provided for @netProfit.
  ///
  /// In en, this message translates to:
  /// **'PROFIT AFTER EXPENSES'**
  String get netProfit;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get name;

  /// No description provided for @netProfit2.
  ///
  /// In en, this message translates to:
  /// **'Profit After Expenses'**
  String get netProfit2;

  /// No description provided for @netQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity After Returns'**
  String get netQuantity;

  /// No description provided for @netQuantitySold.
  ///
  /// In en, this message translates to:
  /// **'Quantity Sold After Returns'**
  String get netQuantitySold;

  /// No description provided for @netPurchaseCost.
  ///
  /// In en, this message translates to:
  /// **'Net Purchase Cost'**
  String get netPurchaseCost;

  /// No description provided for @netRevenue.
  ///
  /// In en, this message translates to:
  /// **'Sales After Returns'**
  String get netRevenue;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password *'**
  String get newPassword;

  /// No description provided for @newPasswordCannotBeTheSameAsCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'New password cannot be the same as current password'**
  String get newPasswordCannotBeTheSameAsCurrentPassword;

  /// No description provided for @newPasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'New passwords do not match'**
  String get newPasswordsDoNotMatch;

  /// No description provided for @newPurchase.
  ///
  /// In en, this message translates to:
  /// **'New Purchase'**
  String get newPurchase;

  /// No description provided for @newSale.
  ///
  /// In en, this message translates to:
  /// **'New Sale'**
  String get newSale;

  /// No description provided for @noActivity.
  ///
  /// In en, this message translates to:
  /// **'No Activity'**
  String get noActivity;

  /// No description provided for @noBrand.
  ///
  /// In en, this message translates to:
  /// **'No Brand'**
  String get noBrand;

  /// No description provided for @noBrandsFound.
  ///
  /// In en, this message translates to:
  /// **'No Brands Found'**
  String get noBrandsFound;

  /// No description provided for @noCategory.
  ///
  /// In en, this message translates to:
  /// **'No Category'**
  String get noCategory;

  /// No description provided for @noCouponsFound.
  ///
  /// In en, this message translates to:
  /// **'No Coupons Found'**
  String get noCouponsFound;

  /// No description provided for @noExpenseCategoriesFound.
  ///
  /// In en, this message translates to:
  /// **'No Expense Categories Found'**
  String get noExpenseCategoriesFound;

  /// No description provided for @noExpensesFound.
  ///
  /// In en, this message translates to:
  /// **'No Expenses Found'**
  String get noExpensesFound;

  /// No description provided for @noLowStock.
  ///
  /// In en, this message translates to:
  /// **'All products have enough stock'**
  String get noLowStock;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No Notifications'**
  String get noNotifications;

  /// No description provided for @noPaymentCollections.
  ///
  /// In en, this message translates to:
  /// **'No Payment Collections'**
  String get noPaymentCollections;

  /// No description provided for @noProducts.
  ///
  /// In en, this message translates to:
  /// **'No Products'**
  String get noProducts;

  /// No description provided for @noProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No Products Found'**
  String get noProductsFound;

  /// No description provided for @noPurchaseReturns.
  ///
  /// In en, this message translates to:
  /// **'No Purchase Returns'**
  String get noPurchaseReturns;

  /// No description provided for @noRolesFound.
  ///
  /// In en, this message translates to:
  /// **'No Roles Found'**
  String get noRolesFound;

  /// No description provided for @noSaleItems.
  ///
  /// In en, this message translates to:
  /// **'No Sale Items'**
  String get noSaleItems;

  /// No description provided for @noSaleReturnsFound.
  ///
  /// In en, this message translates to:
  /// **'No Sale Returns Found'**
  String get noSaleReturnsFound;

  /// No description provided for @noStockAdjustments.
  ///
  /// In en, this message translates to:
  /// **'No Stock Corrections'**
  String get noStockAdjustments;

  /// No description provided for @noStockTransfers.
  ///
  /// In en, this message translates to:
  /// **'No Stock Moves'**
  String get noStockTransfers;

  /// No description provided for @noTaxRatesFound.
  ///
  /// In en, this message translates to:
  /// **'No Tax Rates Found'**
  String get noTaxRatesFound;

  /// No description provided for @noUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No Users Found'**
  String get noUsersFound;

  /// No description provided for @noBrandInformationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No brand information available'**
  String get noBrandInformationAvailable;

  /// No description provided for @noBrandsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No brands available'**
  String get noBrandsAvailable;

  /// No description provided for @noCategoriesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No categories available'**
  String get noCategoriesAvailable;

  /// No description provided for @noCategoriesAvailablePleaseAddCategoriesFirstOrContactSuppor.
  ///
  /// In en, this message translates to:
  /// **'No categories available. Please add categories first or contact support.'**
  String get noCategoriesAvailablePleaseAddCategoriesFirstOrContactSuppor;

  /// No description provided for @noCategoriesFound.
  ///
  /// In en, this message translates to:
  /// **'No categories found'**
  String get noCategoriesFound;

  /// No description provided for @noCategoryFound.
  ///
  /// In en, this message translates to:
  /// **'No category found'**
  String get noCategoryFound;

  /// No description provided for @noCategoryInformationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No category information available'**
  String get noCategoryInformationAvailable;

  /// No description provided for @noCategorySelectedUsingDefaultCategory.
  ///
  /// In en, this message translates to:
  /// **'No category selected. Using default category.'**
  String get noCategorySelectedUsingDefaultCategory;

  /// No description provided for @noCategorySelectedUsingDefault.
  ///
  /// In en, this message translates to:
  /// **'No category selected. Using default.'**
  String get noCategorySelectedUsingDefault;

  /// No description provided for @noCouponsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No coupons available'**
  String get noCouponsAvailable;

  /// No description provided for @noCustomerFound.
  ///
  /// In en, this message translates to:
  /// **'No customer found'**
  String get noCustomerFound;

  /// No description provided for @noCustomerReportAvailable.
  ///
  /// In en, this message translates to:
  /// **'No customer report available'**
  String get noCustomerReportAvailable;

  /// No description provided for @noDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noDataAvailable;

  /// No description provided for @noDeletedRecords.
  ///
  /// In en, this message translates to:
  /// **'No deleted records'**
  String get noDeletedRecords;

  /// No description provided for @noDepositCategoriesFound.
  ///
  /// In en, this message translates to:
  /// **'No deposit categories found'**
  String get noDepositCategoriesFound;

  /// No description provided for @noDepositInformationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No deposit information available'**
  String get noDepositInformationAvailable;

  /// No description provided for @noDepositsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No deposits available'**
  String get noDepositsAvailable;

  /// No description provided for @noExpenseCategoriesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No expense categories available.'**
  String get noExpenseCategoriesAvailable;

  /// No description provided for @noExpenseCategoriesFound2.
  ///
  /// In en, this message translates to:
  /// **'No expense categories found'**
  String get noExpenseCategoriesFound2;

  /// No description provided for @noExpenseInformationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No expense information available'**
  String get noExpenseInformationAvailable;

  /// No description provided for @noExpenseReportAvailable.
  ///
  /// In en, this message translates to:
  /// **'No expense report available'**
  String get noExpenseReportAvailable;

  /// No description provided for @noExpensesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No expenses available'**
  String get noExpensesAvailable;

  /// No description provided for @noItemsAddedYet.
  ///
  /// In en, this message translates to:
  /// **'No items added yet.'**
  String get noItemsAddedYet;

  /// No description provided for @noItemsAddedClickTheButtonToAddItems.
  ///
  /// In en, this message translates to:
  /// **'No items added. Click the + button to add items.'**
  String get noItemsAddedClickTheButtonToAddItems;

  /// No description provided for @noItemsAddedClickTheButtonToAddWeightLossItems.
  ///
  /// In en, this message translates to:
  /// **'No items added. Click the + button to add weight loss items.'**
  String get noItemsAddedClickTheButtonToAddWeightLossItems;

  /// No description provided for @noItemsAddedClickTheButtonToAddWeightWastageItems.
  ///
  /// In en, this message translates to:
  /// **'No items added. Click the + button to add weight wastage items.'**
  String get noItemsAddedClickTheButtonToAddWeightWastageItems;

  /// No description provided for @noItemsAvailableFromThisPurchase.
  ///
  /// In en, this message translates to:
  /// **'No items available from this purchase'**
  String get noItemsAvailableFromThisPurchase;

  /// No description provided for @noItemsAvailableInThisPurchase.
  ///
  /// In en, this message translates to:
  /// **'No items available in this purchase'**
  String get noItemsAvailableInThisPurchase;

  /// No description provided for @noItemsFound.
  ///
  /// In en, this message translates to:
  /// **'No items found'**
  String get noItemsFound;

  /// No description provided for @noOutletFound.
  ///
  /// In en, this message translates to:
  /// **'No branch found'**
  String get noOutletFound;

  /// No description provided for @noOutletInformationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No branch information available'**
  String get noOutletInformationAvailable;

  /// No description provided for @noOutletsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No outlets available'**
  String get noOutletsAvailable;

  /// No description provided for @noOutletsFound.
  ///
  /// In en, this message translates to:
  /// **'No branches found'**
  String get noOutletsFound;

  /// No description provided for @noPaymentCollectionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No payment collections available'**
  String get noPaymentCollectionsAvailable;

  /// No description provided for @noPaymentTypeFound.
  ///
  /// In en, this message translates to:
  /// **'No payment method found'**
  String get noPaymentTypeFound;

  /// No description provided for @noPaymentTypeInformationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No payment method information available'**
  String get noPaymentTypeInformationAvailable;

  /// No description provided for @noPaymentTypesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No payment methods available'**
  String get noPaymentTypesAvailable;

  /// No description provided for @noPermissionsFound.
  ///
  /// In en, this message translates to:
  /// **'No permissions found'**
  String get noPermissionsFound;

  /// No description provided for @noProductFound.
  ///
  /// In en, this message translates to:
  /// **'No product found'**
  String get noProductFound;

  /// No description provided for @noProductInformationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No product information available'**
  String get noProductInformationAvailable;

  /// No description provided for @noProductsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No products available'**
  String get noProductsAvailable;

  /// No description provided for @noProductsAvailable2.
  ///
  /// In en, this message translates to:
  /// **'No products available.'**
  String get noProductsAvailable2;

  /// No description provided for @noProductsAvailablePleaseAddProductsFirst.
  ///
  /// In en, this message translates to:
  /// **'No products available. Please add products first.'**
  String get noProductsAvailablePleaseAddProductsFirst;

  /// No description provided for @noProductsFound2.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get noProductsFound2;

  /// No description provided for @noProfitLossReportAvailable.
  ///
  /// In en, this message translates to:
  /// **'No profit & loss report available'**
  String get noProfitLossReportAvailable;

  /// No description provided for @noPurchaseInformationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No purchase information available'**
  String get noPurchaseInformationAvailable;

  /// No description provided for @noPurchaseReportAvailable.
  ///
  /// In en, this message translates to:
  /// **'No purchase report available'**
  String get noPurchaseReportAvailable;

  /// No description provided for @noPurchaseReturnsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No purchase returns available'**
  String get noPurchaseReturnsAvailable;

  /// No description provided for @noPurchasesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No purchases available'**
  String get noPurchasesAvailable;

  /// No description provided for @noRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'No recent activity'**
  String get noRecentActivity;

  /// No description provided for @noReturnItemsAdded.
  ///
  /// In en, this message translates to:
  /// **'No return items added.'**
  String get noReturnItemsAdded;

  /// No description provided for @noReturnItemsAddedSelectASaleAndClick.
  ///
  /// In en, this message translates to:
  /// **'No return items added. Select a sale and click +.'**
  String get noReturnItemsAddedSelectASaleAndClick;

  /// No description provided for @noRoleInformationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No role information available'**
  String get noRoleInformationAvailable;

  /// No description provided for @noRolesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No roles available'**
  String get noRolesAvailable;

  /// No description provided for @noSaleInformationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No sale information available'**
  String get noSaleInformationAvailable;

  /// No description provided for @noSaleReportAvailable.
  ///
  /// In en, this message translates to:
  /// **'No sale report available'**
  String get noSaleReportAvailable;

  /// No description provided for @noSaleReturnInformationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No sale return information available'**
  String get noSaleReturnInformationAvailable;

  /// No description provided for @noSaleReturnsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No sale returns available'**
  String get noSaleReturnsAvailable;

  /// No description provided for @noSalesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No sales available'**
  String get noSalesAvailable;

  /// No description provided for @noStockAdjustmentsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No stock corrections available'**
  String get noStockAdjustmentsAvailable;

  /// No description provided for @noStockDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No stock data available'**
  String get noStockDataAvailable;

  /// No description provided for @noStockLedgerEntriesFound.
  ///
  /// In en, this message translates to:
  /// **'No stock history entries found.'**
  String get noStockLedgerEntriesFound;

  /// No description provided for @noStockTransfersAvailable.
  ///
  /// In en, this message translates to:
  /// **'No stock moves available'**
  String get noStockTransfersAvailable;

  /// No description provided for @noSupplierFound.
  ///
  /// In en, this message translates to:
  /// **'No supplier found'**
  String get noSupplierFound;

  /// No description provided for @noSupplierReportAvailable.
  ///
  /// In en, this message translates to:
  /// **'No supplier report available'**
  String get noSupplierReportAvailable;

  /// No description provided for @noTaxRatesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No tax rates available'**
  String get noTaxRatesAvailable;

  /// No description provided for @noUserFound.
  ///
  /// In en, this message translates to:
  /// **'No user found'**
  String get noUserFound;

  /// No description provided for @noUserInformationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No user information available'**
  String get noUserInformationAvailable;

  /// No description provided for @noUsersAvailable.
  ///
  /// In en, this message translates to:
  /// **'No users available'**
  String get noUsersAvailable;

  /// No description provided for @noWarehouseFound.
  ///
  /// In en, this message translates to:
  /// **'No warehouse found'**
  String get noWarehouseFound;

  /// No description provided for @noWarehouseInformationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No warehouse information available'**
  String get noWarehouseInformationAvailable;

  /// No description provided for @noWarehousesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No warehouses available'**
  String get noWarehousesAvailable;

  /// No description provided for @noWarehousesAvailable2.
  ///
  /// In en, this message translates to:
  /// **'No warehouses available.'**
  String get noWarehousesAvailable2;

  /// No description provided for @noWarehousesAvailablePleaseCreateAWarehouseFirst.
  ///
  /// In en, this message translates to:
  /// **'No warehouses available. Please create a warehouse first.'**
  String get noWarehousesAvailablePleaseCreateAWarehouseFirst;

  /// No description provided for @noWarehousesFound.
  ///
  /// In en, this message translates to:
  /// **'No warehouses found'**
  String get noWarehousesFound;

  /// No description provided for @noWeightLossInformationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No weight loss information available'**
  String get noWeightLossInformationAvailable;

  /// No description provided for @noWeightLossItemsFound.
  ///
  /// In en, this message translates to:
  /// **'No weight loss items found'**
  String get noWeightLossItemsFound;

  /// No description provided for @noWeightLossRecordsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No weight loss records available'**
  String get noWeightLossRecordsAvailable;

  /// No description provided for @noWeightWastageInformationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No weight wastage information available'**
  String get noWeightWastageInformationAvailable;

  /// No description provided for @noWeightWastageItemsFound.
  ///
  /// In en, this message translates to:
  /// **'No weight wastage items found'**
  String get noWeightWastageItemsFound;

  /// No description provided for @noWeightWastageRecordsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No weight wastage records available'**
  String get noWeightWastageRecordsAvailable;

  /// No description provided for @noneManual.
  ///
  /// In en, this message translates to:
  /// **'None / Manual'**
  String get noneManual;

  /// No description provided for @noteBrandCodeMustBeUnique.
  ///
  /// In en, this message translates to:
  /// **'Note: Brand code must be unique'**
  String get noteBrandCodeMustBeUnique;

  /// No description provided for @noteCategoryCodeMustBeUnique.
  ///
  /// In en, this message translates to:
  /// **'Note: Category code must be unique'**
  String get noteCategoryCodeMustBeUnique;

  /// No description provided for @noteProductCodeMustBeUnique.
  ///
  /// In en, this message translates to:
  /// **'Note: Product code must be unique'**
  String get noteProductCodeMustBeUnique;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @operatingProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit from Daily Business'**
  String get operatingProfit;

  /// No description provided for @optionalProductBarcode.
  ///
  /// In en, this message translates to:
  /// **'Optional product barcode'**
  String get optionalProductBarcode;

  /// No description provided for @original.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get original;

  /// No description provided for @originalQuantity.
  ///
  /// In en, this message translates to:
  /// **'Original Quantity:'**
  String get originalQuantity;

  /// No description provided for @otherIncome.
  ///
  /// In en, this message translates to:
  /// **'Other Income'**
  String get otherIncome;

  /// No description provided for @outlet.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get outlet;

  /// No description provided for @outlet2.
  ///
  /// In en, this message translates to:
  /// **'Branch *'**
  String get outlet2;

  /// No description provided for @outletCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Branch Created Successfully!'**
  String get outletCreatedSuccessfully;

  /// No description provided for @outletDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Branch Deleted Successfully!'**
  String get outletDeletedSuccessfully;

  /// No description provided for @outletDetails.
  ///
  /// In en, this message translates to:
  /// **'Branch Details'**
  String get outletDetails;

  /// No description provided for @outletInformation.
  ///
  /// In en, this message translates to:
  /// **'Branch Information'**
  String get outletInformation;

  /// No description provided for @outletName.
  ///
  /// In en, this message translates to:
  /// **'Branch Name'**
  String get outletName;

  /// No description provided for @outletUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Branch Updated Successfully'**
  String get outletUpdatedSuccessfully;

  /// No description provided for @outletUpdatedSuccessfully2.
  ///
  /// In en, this message translates to:
  /// **'Branch Updated Successfully!'**
  String get outletUpdatedSuccessfully2;

  /// No description provided for @outlets.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get outlets;

  /// No description provided for @outstanding.
  ///
  /// In en, this message translates to:
  /// **'Amount Due'**
  String get outstanding;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @paidAmount.
  ///
  /// In en, this message translates to:
  /// **'Paid Amount'**
  String get paidAmount;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @password2.
  ///
  /// In en, this message translates to:
  /// **'Password *'**
  String get password2;

  /// No description provided for @passwordInformation.
  ///
  /// In en, this message translates to:
  /// **'Password Information'**
  String get passwordInformation;

  /// No description provided for @passwordRequirements.
  ///
  /// In en, this message translates to:
  /// **'Password Requirements:'**
  String get passwordRequirements;

  /// No description provided for @passwordChangedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully!'**
  String get passwordChangedSuccessfully;

  /// No description provided for @passwordMustBeAtLeast6CharactersLong.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters long'**
  String get passwordMustBeAtLeast6CharactersLong;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @passwordsMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords match'**
  String get passwordsMatch;

  /// No description provided for @paymentCollection.
  ///
  /// In en, this message translates to:
  /// **'Payment Received'**
  String get paymentCollection;

  /// No description provided for @paymentCollectionRecordedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded successfully!'**
  String get paymentCollectionRecordedSuccessfully;

  /// No description provided for @paymentCollections.
  ///
  /// In en, this message translates to:
  /// **'Payments Received'**
  String get paymentCollections;

  /// No description provided for @paymentType.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentType;

  /// No description provided for @paymentTypeCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Payment method added successfully!'**
  String get paymentTypeCreatedSuccessfully;

  /// No description provided for @paymentTypeDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Payment method deleted successfully!'**
  String get paymentTypeDeletedSuccessfully;

  /// No description provided for @paymentTypeDetails.
  ///
  /// In en, this message translates to:
  /// **'Payment Method Details'**
  String get paymentTypeDetails;

  /// No description provided for @paymentTypeInformation.
  ///
  /// In en, this message translates to:
  /// **'Payment Method Details'**
  String get paymentTypeInformation;

  /// No description provided for @paymentTypeName.
  ///
  /// In en, this message translates to:
  /// **'Payment Method Name *'**
  String get paymentTypeName;

  /// No description provided for @paymentTypeRestoredSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Payment method restored successfully!'**
  String get paymentTypeRestoredSuccessfully;

  /// No description provided for @paymentTypeUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Payment method updated successfully'**
  String get paymentTypeUpdatedSuccessfully;

  /// No description provided for @paymentTypeUpdatedSuccessfully2.
  ///
  /// In en, this message translates to:
  /// **'Payment method updated successfully!'**
  String get paymentTypeUpdatedSuccessfully2;

  /// No description provided for @paymentTypeIsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Payment method has been deleted'**
  String get paymentTypeIsDeleted;

  /// No description provided for @paymentTypes.
  ///
  /// In en, this message translates to:
  /// **'Payment Methods'**
  String get paymentTypes;

  /// No description provided for @percentage.
  ///
  /// In en, this message translates to:
  /// **'Percentage (%)'**
  String get percentage;

  /// No description provided for @percentageLoss.
  ///
  /// In en, this message translates to:
  /// **'Percentage Loss'**
  String get percentageLoss;

  /// No description provided for @percentageWastage.
  ///
  /// In en, this message translates to:
  /// **'Percentage Wastage'**
  String get percentageWastage;

  /// No description provided for @permissions.
  ///
  /// In en, this message translates to:
  /// **'Access Permissions'**
  String get permissions;

  /// No description provided for @permissions2.
  ///
  /// In en, this message translates to:
  /// **'Access Permissions *'**
  String get permissions2;

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal Details'**
  String get personalDetails;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// No description provided for @pickImage.
  ///
  /// In en, this message translates to:
  /// **'Pick Image'**
  String get pickImage;

  /// No description provided for @pleaseAddAtLeastOneAdjustmentItem.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one item to correct.'**
  String get pleaseAddAtLeastOneAdjustmentItem;

  /// No description provided for @pleaseAddAtLeastOneItem.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one item'**
  String get pleaseAddAtLeastOneItem;

  /// No description provided for @pleaseAddAtLeastOneItemToReturn.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one item to return'**
  String get pleaseAddAtLeastOneItemToReturn;

  /// No description provided for @pleaseAddAtLeastOneProduct.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one product'**
  String get pleaseAddAtLeastOneProduct;

  /// No description provided for @pleaseAddAtLeastOneReturnItem.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one return item'**
  String get pleaseAddAtLeastOneReturnItem;

  /// No description provided for @pleaseAddAtLeastOneWeightLossItem.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one weight loss item'**
  String get pleaseAddAtLeastOneWeightLossItem;

  /// No description provided for @pleaseAddAtLeastOneWeightWastageItem.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one weight wastage item'**
  String get pleaseAddAtLeastOneWeightWastageItem;

  /// No description provided for @pleaseCheckYourConnectionAndTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please check your connection and try again.'**
  String get pleaseCheckYourConnectionAndTryAgain;

  /// No description provided for @pleaseCompleteAllRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please complete all required fields'**
  String get pleaseCompleteAllRequiredFields;

  /// No description provided for @pleaseConfirmYourNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your new password'**
  String get pleaseConfirmYourNewPassword;

  /// No description provided for @pleaseEnterANewPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter a new password'**
  String get pleaseEnterANewPassword;

  /// No description provided for @pleaseEnterAReason.
  ///
  /// In en, this message translates to:
  /// **'Please enter a reason'**
  String get pleaseEnterAReason;

  /// No description provided for @pleaseEnterAReference.
  ///
  /// In en, this message translates to:
  /// **'Please enter a reference'**
  String get pleaseEnterAReference;

  /// No description provided for @pleaseEnterAValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid amount'**
  String get pleaseEnterAValidAmount;

  /// No description provided for @pleaseEnterAValidDiscountValue.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid discount value'**
  String get pleaseEnterAValidDiscountValue;

  /// No description provided for @pleaseEnterAValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get pleaseEnterAValidEmail;

  /// No description provided for @pleaseEnterAValidMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid mobile number'**
  String get pleaseEnterAValidMobileNumber;

  /// No description provided for @pleaseEnterAValidPrice.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid price'**
  String get pleaseEnterAValidPrice;

  /// No description provided for @pleaseEnterAValidRate.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid rate'**
  String get pleaseEnterAValidRate;

  /// No description provided for @pleaseEnterAValidStockQuantity.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid stock quantity'**
  String get pleaseEnterAValidStockQuantity;

  /// No description provided for @pleaseEnterCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Please enter category name'**
  String get pleaseEnterCategoryName;

  /// No description provided for @pleaseEnterPaymentTypeName.
  ///
  /// In en, this message translates to:
  /// **'Please enter payment method name'**
  String get pleaseEnterPaymentTypeName;

  /// No description provided for @pleaseEnterReference.
  ///
  /// In en, this message translates to:
  /// **'Please enter reference'**
  String get pleaseEnterReference;

  /// No description provided for @pleaseEnterReferenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter reference number'**
  String get pleaseEnterReferenceNumber;

  /// No description provided for @pleaseEnterYourCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your current password'**
  String get pleaseEnterYourCurrentPassword;

  /// No description provided for @pleaseFillAllRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all required fields'**
  String get pleaseFillAllRequiredFields;

  /// No description provided for @pleaseFillNameAndAmountFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill name and amount fields'**
  String get pleaseFillNameAndAmountFields;

  /// No description provided for @pleaseSelectADestinationOutlet.
  ///
  /// In en, this message translates to:
  /// **'Please select the destination branch'**
  String get pleaseSelectADestinationOutlet;

  /// No description provided for @pleaseSelectAProduct.
  ///
  /// In en, this message translates to:
  /// **'Please select a product'**
  String get pleaseSelectAProduct;

  /// No description provided for @pleaseSelectAPurchase.
  ///
  /// In en, this message translates to:
  /// **'Please select a purchase'**
  String get pleaseSelectAPurchase;

  /// No description provided for @pleaseSelectASourceWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Please select a source warehouse'**
  String get pleaseSelectASourceWarehouse;

  /// No description provided for @pleaseSelectAWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Please select a warehouse'**
  String get pleaseSelectAWarehouse;

  /// No description provided for @pleaseSelectAWarehouseOrOutlet.
  ///
  /// In en, this message translates to:
  /// **'Please select a warehouse or branch'**
  String get pleaseSelectAWarehouseOrOutlet;

  /// No description provided for @pleaseSelectAnOutlet.
  ///
  /// In en, this message translates to:
  /// **'Please select a branch'**
  String get pleaseSelectAnOutlet;

  /// No description provided for @pleaseSelectAtLeastOneRole.
  ///
  /// In en, this message translates to:
  /// **'Please choose at least one staff role'**
  String get pleaseSelectAtLeastOneRole;

  /// No description provided for @pleaseSelectSale.
  ///
  /// In en, this message translates to:
  /// **'Please select sale'**
  String get pleaseSelectSale;

  /// No description provided for @pleaseWaitUntilSaleItemsAreLoaded.
  ///
  /// In en, this message translates to:
  /// **'Please wait until sale items are loaded'**
  String get pleaseWaitUntilSaleItemsAreLoaded;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @price2.
  ///
  /// In en, this message translates to:
  /// **'Price *'**
  String get price2;

  /// No description provided for @priceCannotBeNegative.
  ///
  /// In en, this message translates to:
  /// **'Price cannot be negative'**
  String get priceCannotBeNegative;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @product2.
  ///
  /// In en, this message translates to:
  /// **'Product *'**
  String get product2;

  /// No description provided for @productCategories.
  ///
  /// In en, this message translates to:
  /// **'Product Categories'**
  String get productCategories;

  /// No description provided for @productCategory.
  ///
  /// In en, this message translates to:
  /// **'Product Category'**
  String get productCategory;

  /// No description provided for @productCategoryCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Product Category Created Successfully!'**
  String get productCategoryCreatedSuccessfully;

  /// No description provided for @productCategoryDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Product Category Deleted Successfully!'**
  String get productCategoryDeletedSuccessfully;

  /// No description provided for @productCategoryDetails.
  ///
  /// In en, this message translates to:
  /// **'Product Category Details'**
  String get productCategoryDetails;

  /// No description provided for @productCategoryInformation.
  ///
  /// In en, this message translates to:
  /// **'Product Category Information'**
  String get productCategoryInformation;

  /// No description provided for @productCategoryUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Product Category Updated Successfully'**
  String get productCategoryUpdatedSuccessfully;

  /// No description provided for @productCategoryUpdatedSuccessfully2.
  ///
  /// In en, this message translates to:
  /// **'Product Category Updated Successfully!'**
  String get productCategoryUpdatedSuccessfully2;

  /// No description provided for @productCode.
  ///
  /// In en, this message translates to:
  /// **'Product Code *'**
  String get productCode;

  /// No description provided for @productCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Product Created Successfully!'**
  String get productCreatedSuccessfully;

  /// No description provided for @productDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Product Deleted Successfully!'**
  String get productDeletedSuccessfully;

  /// No description provided for @productDetails.
  ///
  /// In en, this message translates to:
  /// **'Product Details'**
  String get productDetails;

  /// No description provided for @productId.
  ///
  /// In en, this message translates to:
  /// **'Product ID'**
  String get productId;

  /// No description provided for @productImage.
  ///
  /// In en, this message translates to:
  /// **'Product Image'**
  String get productImage;

  /// No description provided for @productInformation.
  ///
  /// In en, this message translates to:
  /// **'Product Information'**
  String get productInformation;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product Name *'**
  String get productName;

  /// No description provided for @productOverview.
  ///
  /// In en, this message translates to:
  /// **'Product Overview'**
  String get productOverview;

  /// No description provided for @productUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Product Updated Successfully'**
  String get productUpdatedSuccessfully;

  /// No description provided for @productUpdatedSuccessfully2.
  ///
  /// In en, this message translates to:
  /// **'Product Updated Successfully!'**
  String get productUpdatedSuccessfully2;

  /// No description provided for @productCodeCannotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Product code cannot be empty'**
  String get productCodeCannotBeEmpty;

  /// No description provided for @productCreatedButImageUploadFailedRetryFromProductDetails.
  ///
  /// In en, this message translates to:
  /// **'Product added, but the image could not be uploaded. Try again from the product details.'**
  String get productCreatedButImageUploadFailedRetryFromProductDetails;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @productsWillAppearHereOnceAdded.
  ///
  /// In en, this message translates to:
  /// **'Products will appear here once added'**
  String get productsWillAppearHereOnceAdded;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @profitLossReport.
  ///
  /// In en, this message translates to:
  /// **'Profit and Loss Report'**
  String get profitLossReport;

  /// No description provided for @profitLossReports.
  ///
  /// In en, this message translates to:
  /// **'Profit and Loss Reports'**
  String get profitLossReports;

  /// No description provided for @purchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get purchase;

  /// No description provided for @purchaseCannotChange.
  ///
  /// In en, this message translates to:
  /// **'Purchase (Cannot change)'**
  String get purchaseCannotChange;

  /// No description provided for @purchase2.
  ///
  /// In en, this message translates to:
  /// **'Purchase *'**
  String get purchase2;

  /// No description provided for @purchaseDate.
  ///
  /// In en, this message translates to:
  /// **'Purchase Date'**
  String get purchaseDate;

  /// No description provided for @purchaseDate2.
  ///
  /// In en, this message translates to:
  /// **'Purchase Date *'**
  String get purchaseDate2;

  /// No description provided for @purchaseDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Purchase Deleted Successfully!'**
  String get purchaseDeletedSuccessfully;

  /// No description provided for @purchaseDetails.
  ///
  /// In en, this message translates to:
  /// **'Purchase Details'**
  String get purchaseDetails;

  /// No description provided for @purchaseDue.
  ///
  /// In en, this message translates to:
  /// **'Amount Due for Purchase'**
  String get purchaseDue;

  /// No description provided for @purchaseInformation.
  ///
  /// In en, this message translates to:
  /// **'Purchase Information'**
  String get purchaseInformation;

  /// No description provided for @purchaseItems.
  ///
  /// In en, this message translates to:
  /// **'Purchase Items'**
  String get purchaseItems;

  /// No description provided for @purchaseMade.
  ///
  /// In en, this message translates to:
  /// **'Purchase Date'**
  String get purchaseMade;

  /// No description provided for @purchaseReference.
  ///
  /// In en, this message translates to:
  /// **'Purchase Reference Number'**
  String get purchaseReference;

  /// No description provided for @purchaseReports.
  ///
  /// In en, this message translates to:
  /// **'Purchase Reports'**
  String get purchaseReports;

  /// No description provided for @purchaseRestoredSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Purchase Restored Successfully!'**
  String get purchaseRestoredSuccessfully;

  /// No description provided for @purchaseReturnDetail.
  ///
  /// In en, this message translates to:
  /// **'Purchase Return Details'**
  String get purchaseReturnDetail;

  /// No description provided for @purchaseReturnList.
  ///
  /// In en, this message translates to:
  /// **'Purchase Returns'**
  String get purchaseReturnList;

  /// No description provided for @purchaseReturns.
  ///
  /// In en, this message translates to:
  /// **'Purchase Returns'**
  String get purchaseReturns;

  /// No description provided for @purchaseSummary.
  ///
  /// In en, this message translates to:
  /// **'Purchase Summary'**
  String get purchaseSummary;

  /// No description provided for @purchaseUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Purchase Updated Successfully'**
  String get purchaseUpdatedSuccessfully;

  /// No description provided for @purchaseUpdatedSuccessfully2.
  ///
  /// In en, this message translates to:
  /// **'Purchase Updated Successfully!'**
  String get purchaseUpdatedSuccessfully2;

  /// No description provided for @purchaseCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Purchase created successfully'**
  String get purchaseCreatedSuccessfully;

  /// No description provided for @purchaseIsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Purchase is Deleted'**
  String get purchaseIsDeleted;

  /// No description provided for @purchaseReturnsWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Purchase returns will appear here'**
  String get purchaseReturnsWillAppearHere;

  /// No description provided for @purchasedBy.
  ///
  /// In en, this message translates to:
  /// **'Purchased By'**
  String get purchasedBy;

  /// No description provided for @purchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get purchases;

  /// No description provided for @qty.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get qty;

  /// No description provided for @qtyIn.
  ///
  /// In en, this message translates to:
  /// **'Quantity In'**
  String get qtyIn;

  /// No description provided for @qtyOut.
  ///
  /// In en, this message translates to:
  /// **'Quantity Out'**
  String get qtyOut;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @quantity2.
  ///
  /// In en, this message translates to:
  /// **'Quantity *'**
  String get quantity2;

  /// No description provided for @quantityMustBeGreaterThan0.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be greater than 0'**
  String get quantityMustBeGreaterThan0;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate (%) *'**
  String get rate;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @reason2.
  ///
  /// In en, this message translates to:
  /// **'Reason *'**
  String get reason2;

  /// No description provided for @reasonForThisSpecificItemSWeightLoss.
  ///
  /// In en, this message translates to:
  /// **'Why was this item lighter than expected?'**
  String get reasonForThisSpecificItemSWeightLoss;

  /// No description provided for @reasonForThisSpecificItemSWeightWastage.
  ///
  /// In en, this message translates to:
  /// **'Why was some of this item wasted?'**
  String get reasonForThisSpecificItemSWeightWastage;

  /// No description provided for @receiptReady.
  ///
  /// In en, this message translates to:
  /// **'Receipt ready'**
  String get receiptReady;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivity;

  /// No description provided for @recordYourFirstPaymentCollectionToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Record your first payment to get started'**
  String get recordYourFirstPaymentCollectionToGetStarted;

  /// No description provided for @recordedBy.
  ///
  /// In en, this message translates to:
  /// **'Recorded By'**
  String get recordedBy;

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get reference;

  /// No description provided for @referenceOptional.
  ///
  /// In en, this message translates to:
  /// **'Reference (Optional)'**
  String get referenceOptional;

  /// No description provided for @reference2.
  ///
  /// In en, this message translates to:
  /// **'Reference *'**
  String get reference2;

  /// No description provided for @referenceNoOptional.
  ///
  /// In en, this message translates to:
  /// **'Reference Number (Optional)'**
  String get referenceNoOptional;

  /// No description provided for @referenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Reference Number *'**
  String get referenceNumber;

  /// No description provided for @referenceIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Reference is required'**
  String get referenceIsRequired;

  /// No description provided for @relatedInformation.
  ///
  /// In en, this message translates to:
  /// **'Related Information'**
  String get relatedInformation;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining Amount'**
  String get remaining;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @reportType.
  ///
  /// In en, this message translates to:
  /// **'Report Type'**
  String get reportType;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @restoreRecord.
  ///
  /// In en, this message translates to:
  /// **'Restore record?'**
  String get restoreRecord;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @retryLoadingCategories.
  ///
  /// In en, this message translates to:
  /// **'Try Loading Categories Again'**
  String get retryLoadingCategories;

  /// No description provided for @returnDate.
  ///
  /// In en, this message translates to:
  /// **'Return Date'**
  String get returnDate;

  /// No description provided for @returnItems.
  ///
  /// In en, this message translates to:
  /// **'Return Items'**
  String get returnItems;

  /// No description provided for @returnQuantity.
  ///
  /// In en, this message translates to:
  /// **'Return Quantity *'**
  String get returnQuantity;

  /// No description provided for @returnRevenue.
  ///
  /// In en, this message translates to:
  /// **'Money Returned'**
  String get returnRevenue;

  /// No description provided for @returnSummary.
  ///
  /// In en, this message translates to:
  /// **'Return Summary'**
  String get returnSummary;

  /// No description provided for @returnQuantityCannotBeGreaterThanSoldQuantity.
  ///
  /// In en, this message translates to:
  /// **'Return quantity cannot be greater than sold quantity'**
  String get returnQuantityCannotBeGreaterThanSoldQuantity;

  /// No description provided for @returnedItems.
  ///
  /// In en, this message translates to:
  /// **'Returned Items'**
  String get returnedItems;

  /// No description provided for @returnedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Returned Quantity'**
  String get returnedQuantity;

  /// No description provided for @returnsValue.
  ///
  /// In en, this message translates to:
  /// **'Value of Returned Items'**
  String get returnsValue;

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Sales Income'**
  String get revenue;

  /// No description provided for @revenueVsExpenses.
  ///
  /// In en, this message translates to:
  /// **'Sales Income vs Spending'**
  String get revenueVsExpenses;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @roleAssignment.
  ///
  /// In en, this message translates to:
  /// **'Assign Staff Role'**
  String get roleAssignment;

  /// No description provided for @roleCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Role Created Successfully!'**
  String get roleCreatedSuccessfully;

  /// No description provided for @roleDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Role Deleted Successfully!'**
  String get roleDeletedSuccessfully;

  /// No description provided for @roleDetails.
  ///
  /// In en, this message translates to:
  /// **'Role Details'**
  String get roleDetails;

  /// No description provided for @roleName.
  ///
  /// In en, this message translates to:
  /// **'Staff Role Name *'**
  String get roleName;

  /// No description provided for @roleUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Role Updated Successfully!'**
  String get roleUpdatedSuccessfully;

  /// No description provided for @roleUpdatedSucessfully.
  ///
  /// In en, this message translates to:
  /// **'Role Updated Sucessfully'**
  String get roleUpdatedSucessfully;

  /// No description provided for @roleNameCannotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter a staff role name'**
  String get roleNameCannotBeEmpty;

  /// No description provided for @roleNameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a staff role name'**
  String get roleNameIsRequired;

  /// No description provided for @roles.
  ///
  /// In en, this message translates to:
  /// **'Staff Roles'**
  String get roles;

  /// No description provided for @sale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get sale;

  /// No description provided for @sale2.
  ///
  /// In en, this message translates to:
  /// **'Sale *'**
  String get sale2;

  /// No description provided for @saleCompleted.
  ///
  /// In en, this message translates to:
  /// **'Sale Completed'**
  String get saleCompleted;

  /// No description provided for @saleDate.
  ///
  /// In en, this message translates to:
  /// **'Sale Date'**
  String get saleDate;

  /// No description provided for @saleDate2.
  ///
  /// In en, this message translates to:
  /// **'Sale Date *'**
  String get saleDate2;

  /// No description provided for @saleDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Sale Deleted Successfully!'**
  String get saleDeletedSuccessfully;

  /// No description provided for @saleDetails.
  ///
  /// In en, this message translates to:
  /// **'Sale Details'**
  String get saleDetails;

  /// No description provided for @saleInformation.
  ///
  /// In en, this message translates to:
  /// **'Sale Information'**
  String get saleInformation;

  /// No description provided for @saleItem.
  ///
  /// In en, this message translates to:
  /// **'Sale Item *'**
  String get saleItem;

  /// No description provided for @saleItems.
  ///
  /// In en, this message translates to:
  /// **'Sale Items'**
  String get saleItems;

  /// No description provided for @saleReference.
  ///
  /// In en, this message translates to:
  /// **'Sale Reference'**
  String get saleReference;

  /// No description provided for @saleReports.
  ///
  /// In en, this message translates to:
  /// **'Sale Reports'**
  String get saleReports;

  /// No description provided for @saleRestoredSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Sale Restored Successfully!'**
  String get saleRestoredSuccessfully;

  /// No description provided for @saleReturn.
  ///
  /// In en, this message translates to:
  /// **'Sales Return'**
  String get saleReturn;

  /// No description provided for @saleReturnCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Sales return recorded successfully!'**
  String get saleReturnCreatedSuccessfully;

  /// No description provided for @saleReturnDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Sales return deleted successfully!'**
  String get saleReturnDeletedSuccessfully;

  /// No description provided for @saleReturnDetails.
  ///
  /// In en, this message translates to:
  /// **'Sales Return Details'**
  String get saleReturnDetails;

  /// No description provided for @saleReturnInformation.
  ///
  /// In en, this message translates to:
  /// **'Sales Return Details'**
  String get saleReturnInformation;

  /// No description provided for @saleReturnUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Sales return updated successfully!'**
  String get saleReturnUpdatedSuccessfully;

  /// No description provided for @saleReturns.
  ///
  /// In en, this message translates to:
  /// **'Sales Returns'**
  String get saleReturns;

  /// No description provided for @saleSummary.
  ///
  /// In en, this message translates to:
  /// **'Sale Summary'**
  String get saleSummary;

  /// No description provided for @saleUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Sale Updated Successfully'**
  String get saleUpdatedSuccessfully;

  /// No description provided for @saleUpdatedSuccessfully2.
  ///
  /// In en, this message translates to:
  /// **'Sale Updated Successfully!'**
  String get saleUpdatedSuccessfully2;

  /// No description provided for @saleCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Sale created successfully'**
  String get saleCreatedSuccessfully;

  /// No description provided for @saleIsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Sale is Deleted'**
  String get saleIsDeleted;

  /// No description provided for @saleItemIdNotFound.
  ///
  /// In en, this message translates to:
  /// **'Sale item ID not found'**
  String get saleItemIdNotFound;

  /// No description provided for @saleItemIdNotFoundCheckSaleItemIdInApiModel.
  ///
  /// In en, this message translates to:
  /// **'Sale item ID not found. Check sale item id in API/model.'**
  String get saleItemIdNotFoundCheckSaleItemIdInApiModel;

  /// No description provided for @sales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get sales;

  /// No description provided for @salesDetails.
  ///
  /// In en, this message translates to:
  /// **'Sales Details'**
  String get salesDetails;

  /// No description provided for @salesDue.
  ///
  /// In en, this message translates to:
  /// **'Sales Amount Due'**
  String get salesDue;

  /// No description provided for @salesOrders.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get salesOrders;

  /// No description provided for @salesTrendLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Sales in the Last 7 Days'**
  String get salesTrendLast7Days;

  /// No description provided for @salesExported.
  ///
  /// In en, this message translates to:
  /// **'Sales exported'**
  String get salesExported;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @savePurchaseReturn.
  ///
  /// In en, this message translates to:
  /// **'Save Purchase Return'**
  String get savePurchaseReturn;

  /// No description provided for @saveStockTransfer.
  ///
  /// In en, this message translates to:
  /// **'Save Stock Move'**
  String get saveStockTransfer;

  /// No description provided for @searchByNameOrCode.
  ///
  /// In en, this message translates to:
  /// **'Search by name or code...'**
  String get searchByNameOrCode;

  /// No description provided for @searchByNameEmailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Search by name, email, or phone...'**
  String get searchByNameEmailOrPhone;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get selectAll;

  /// No description provided for @selectBrandOptional.
  ///
  /// In en, this message translates to:
  /// **'Select Brand (Optional)'**
  String get selectBrandOptional;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get selectCategory;

  /// No description provided for @selectCategoryOptional.
  ///
  /// In en, this message translates to:
  /// **'Select Category (Optional)'**
  String get selectCategoryOptional;

  /// No description provided for @selectProduct.
  ///
  /// In en, this message translates to:
  /// **'Select Product'**
  String get selectProduct;

  /// No description provided for @selectPurchase.
  ///
  /// In en, this message translates to:
  /// **'Select Purchase'**
  String get selectPurchase;

  /// No description provided for @selectPurchaseItem.
  ///
  /// In en, this message translates to:
  /// **'Select Purchase Item'**
  String get selectPurchaseItem;

  /// No description provided for @selectSale.
  ///
  /// In en, this message translates to:
  /// **'Select Sale'**
  String get selectSale;

  /// No description provided for @selectRole.
  ///
  /// In en, this message translates to:
  /// **'Select Role'**
  String get selectRole;

  /// No description provided for @selectWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Select Warehouse'**
  String get selectWarehouse;

  /// No description provided for @selectAtLeastOnePermission.
  ///
  /// In en, this message translates to:
  /// **'Please choose at least one permission'**
  String get selectAtLeastOnePermission;

  /// No description provided for @selectCategory2.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get selectCategory2;

  /// No description provided for @selectCustomer.
  ///
  /// In en, this message translates to:
  /// **'Select customer'**
  String get selectCustomer;

  /// No description provided for @selectDepositCategory.
  ///
  /// In en, this message translates to:
  /// **'Select deposit category'**
  String get selectDepositCategory;

  /// No description provided for @selectExpenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Select expense category'**
  String get selectExpenseCategory;

  /// No description provided for @selectOutlet.
  ///
  /// In en, this message translates to:
  /// **'Select Outlet'**
  String get selectOutlet;

  /// No description provided for @selectPaymentType.
  ///
  /// In en, this message translates to:
  /// **'Select payment method'**
  String get selectPaymentType;

  /// No description provided for @selectPermissionsForThisRole.
  ///
  /// In en, this message translates to:
  /// **'Choose what staff with this role can do'**
  String get selectPermissionsForThisRole;

  /// No description provided for @selectProduct2.
  ///
  /// In en, this message translates to:
  /// **'Select product'**
  String get selectProduct2;

  /// No description provided for @selectReportType.
  ///
  /// In en, this message translates to:
  /// **'Select report type'**
  String get selectReportType;

  /// No description provided for @selectStatus.
  ///
  /// In en, this message translates to:
  /// **'Select status'**
  String get selectStatus;

  /// No description provided for @selectSupplier.
  ///
  /// In en, this message translates to:
  /// **'Select supplier'**
  String get selectSupplier;

  /// No description provided for @selectUser.
  ///
  /// In en, this message translates to:
  /// **'Select user'**
  String get selectUser;

  /// No description provided for @selectWarehouse2.
  ///
  /// In en, this message translates to:
  /// **'Select warehouse'**
  String get selectWarehouse2;

  /// No description provided for @selectedRoles.
  ///
  /// In en, this message translates to:
  /// **'Selected Roles:'**
  String get selectedRoles;

  /// No description provided for @settingsSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Settings saved successfully!'**
  String get settingsSavedSuccessfully;

  /// No description provided for @shopInformation.
  ///
  /// In en, this message translates to:
  /// **'Shop Details'**
  String get shopInformation;

  /// No description provided for @shopName.
  ///
  /// In en, this message translates to:
  /// **'Shop Name *'**
  String get shopName;

  /// No description provided for @shopSettings.
  ///
  /// In en, this message translates to:
  /// **'Shop Settings'**
  String get shopSettings;

  /// No description provided for @shopNameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Shop name is required'**
  String get shopNameIsRequired;

  /// No description provided for @shopintellInventory.
  ///
  /// In en, this message translates to:
  /// **'ShopAide'**
  String get shopintellInventory;

  /// No description provided for @showingDeletedCategories.
  ///
  /// In en, this message translates to:
  /// **'Showing deleted categories'**
  String get showingDeletedCategories;

  /// No description provided for @showingDeletedDeposits.
  ///
  /// In en, this message translates to:
  /// **'Showing deleted deposits'**
  String get showingDeletedDeposits;

  /// No description provided for @showingDeletedOutlets.
  ///
  /// In en, this message translates to:
  /// **'Showing deleted branches'**
  String get showingDeletedOutlets;

  /// No description provided for @showingDeletedPaymentTypes.
  ///
  /// In en, this message translates to:
  /// **'Showing deleted payment methods'**
  String get showingDeletedPaymentTypes;

  /// No description provided for @showingDeletedProducts.
  ///
  /// In en, this message translates to:
  /// **'Showing deleted products'**
  String get showingDeletedProducts;

  /// No description provided for @showingDeletedPurchases.
  ///
  /// In en, this message translates to:
  /// **'Showing deleted purchases'**
  String get showingDeletedPurchases;

  /// No description provided for @showingDeletedSales.
  ///
  /// In en, this message translates to:
  /// **'Showing deleted sales'**
  String get showingDeletedSales;

  /// No description provided for @showingDeletedWarehouses.
  ///
  /// In en, this message translates to:
  /// **'Showing deleted warehouses'**
  String get showingDeletedWarehouses;

  /// No description provided for @showingDeletedWeightLossRecords.
  ///
  /// In en, this message translates to:
  /// **'Showing deleted weight loss records'**
  String get showingDeletedWeightLossRecords;

  /// No description provided for @showingDeletedWeightWastageRecords.
  ///
  /// In en, this message translates to:
  /// **'Showing deleted weight wastage records'**
  String get showingDeletedWeightWastageRecords;

  /// No description provided for @soldBy.
  ///
  /// In en, this message translates to:
  /// **'Sold By'**
  String get soldBy;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @status2.
  ///
  /// In en, this message translates to:
  /// **'Status *'**
  String get status2;

  /// No description provided for @statusInformation.
  ///
  /// In en, this message translates to:
  /// **'Status Information'**
  String get statusInformation;

  /// No description provided for @stock.
  ///
  /// In en, this message translates to:
  /// **'Stock *'**
  String get stock;

  /// No description provided for @stockAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Stock Correction'**
  String get stockAdjustment;

  /// No description provided for @stockAdjustmentDetails.
  ///
  /// In en, this message translates to:
  /// **'Stock Correction Details'**
  String get stockAdjustmentDetails;

  /// No description provided for @stockAdjustmentRecordedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Stock correction saved successfully'**
  String get stockAdjustmentRecordedSuccessfully;

  /// No description provided for @stockAdjustments.
  ///
  /// In en, this message translates to:
  /// **'Stock Corrections'**
  String get stockAdjustments;

  /// No description provided for @stockLedger.
  ///
  /// In en, this message translates to:
  /// **'Stock History'**
  String get stockLedger;

  /// No description provided for @stockLedgerReport.
  ///
  /// In en, this message translates to:
  /// **'Stock History Report'**
  String get stockLedgerReport;

  /// No description provided for @stockMovementSummary.
  ///
  /// In en, this message translates to:
  /// **'Stock Change Summary'**
  String get stockMovementSummary;

  /// No description provided for @stockReport.
  ///
  /// In en, this message translates to:
  /// **'Stock Report'**
  String get stockReport;

  /// No description provided for @stockReports.
  ///
  /// In en, this message translates to:
  /// **'Stock Reports'**
  String get stockReports;

  /// No description provided for @stockStatus.
  ///
  /// In en, this message translates to:
  /// **'Stock Status'**
  String get stockStatus;

  /// No description provided for @stockTransfer.
  ///
  /// In en, this message translates to:
  /// **'Move Stock'**
  String get stockTransfer;

  /// No description provided for @stockTransferDetail.
  ///
  /// In en, this message translates to:
  /// **'Stock Transfer Details'**
  String get stockTransferDetail;

  /// No description provided for @stockTransfers.
  ///
  /// In en, this message translates to:
  /// **'Stock Transfers'**
  String get stockTransfers;

  /// No description provided for @stockValue.
  ///
  /// In en, this message translates to:
  /// **'Stock Value'**
  String get stockValue;

  /// No description provided for @stockAdjustmentsWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Your stock corrections will appear here'**
  String get stockAdjustmentsWillAppearHere;

  /// No description provided for @stockTransfersWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Your stock transfers will appear here.'**
  String get stockTransfersWillAppearHere;

  /// No description provided for @subTotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal:'**
  String get subTotal;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @supplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplier;

  /// No description provided for @supplierDetails.
  ///
  /// In en, this message translates to:
  /// **'Supplier Details'**
  String get supplierDetails;

  /// No description provided for @supplierId.
  ///
  /// In en, this message translates to:
  /// **'Supplier ID'**
  String get supplierId;

  /// No description provided for @supplierProductSummary.
  ///
  /// In en, this message translates to:
  /// **'Products from This Supplier'**
  String get supplierProductSummary;

  /// No description provided for @supplierReports.
  ///
  /// In en, this message translates to:
  /// **'Supplier Reports'**
  String get supplierReports;

  /// No description provided for @supplierSummary.
  ///
  /// In en, this message translates to:
  /// **'Supplier Summary'**
  String get supplierSummary;

  /// No description provided for @taxManual.
  ///
  /// In en, this message translates to:
  /// **'Tax (%) - Enter Manually'**
  String get taxManual;

  /// No description provided for @taxAmount.
  ///
  /// In en, this message translates to:
  /// **'Tax Amount'**
  String get taxAmount;

  /// No description provided for @taxRate.
  ///
  /// In en, this message translates to:
  /// **'Tax Rate'**
  String get taxRate;

  /// No description provided for @taxRateCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Tax Rate Created Successfully!'**
  String get taxRateCreatedSuccessfully;

  /// No description provided for @taxRateInformation.
  ///
  /// In en, this message translates to:
  /// **'Tax Rate Information'**
  String get taxRateInformation;

  /// No description provided for @taxRates.
  ///
  /// In en, this message translates to:
  /// **'Tax Rates'**
  String get taxRates;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @thisPaymentTypeHasBeenDeletedAndCannotBeUpdated.
  ///
  /// In en, this message translates to:
  /// **'This payment method has been deleted and cannot be updated.'**
  String get thisPaymentTypeHasBeenDeletedAndCannotBeUpdated;

  /// No description provided for @thisPurchaseHasBeenDeletedAndCannotBeUpdated.
  ///
  /// In en, this message translates to:
  /// **'This purchase has been deleted and cannot be updated.'**
  String get thisPurchaseHasBeenDeletedAndCannotBeUpdated;

  /// No description provided for @thisSaleHasBeenDeletedAndCannotBeUpdated.
  ///
  /// In en, this message translates to:
  /// **'This sale has been deleted and cannot be updated.'**
  String get thisSaleHasBeenDeletedAndCannotBeUpdated;

  /// No description provided for @thisSaleHasNoItems.
  ///
  /// In en, this message translates to:
  /// **'This sale has no items.'**
  String get thisSaleHasNoItems;

  /// No description provided for @thisWarehouseHasBeenDeletedAndCannotBeUpdated.
  ///
  /// In en, this message translates to:
  /// **'This warehouse has been deleted and cannot be updated.'**
  String get thisWarehouseHasBeenDeletedAndCannotBeUpdated;

  /// No description provided for @thisWeightLossRecordHasBeenDeletedAndCannotBeUpdated.
  ///
  /// In en, this message translates to:
  /// **'This weight loss record has been deleted and cannot be updated.'**
  String get thisWeightLossRecordHasBeenDeletedAndCannotBeUpdated;

  /// No description provided for @thisWeightWastageRecordHasBeenDeletedAndCannotBeUpdated.
  ///
  /// In en, this message translates to:
  /// **'This weight wastage record has been deleted and cannot be updated.'**
  String get thisWeightWastageRecordHasBeenDeletedAndCannotBeUpdated;

  /// No description provided for @tipSelectRolesFromDropdownToAssignToUser.
  ///
  /// In en, this message translates to:
  /// **'Tip: Select roles from dropdown to assign to user'**
  String get tipSelectRolesFromDropdownToAssignToUser;

  /// No description provided for @toDate.
  ///
  /// In en, this message translates to:
  /// **'To Date'**
  String get toDate;

  /// No description provided for @toOutlet.
  ///
  /// In en, this message translates to:
  /// **'Destination Branch'**
  String get toOutlet;

  /// No description provided for @toPay.
  ///
  /// In en, this message translates to:
  /// **'Amount to Pay'**
  String get toPay;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @todaySExpenses.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Spending'**
  String get todaySExpenses;

  /// No description provided for @todaySProfit.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Profit'**
  String get todaySProfit;

  /// No description provided for @todaySSales.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Sales'**
  String get todaySSales;

  /// No description provided for @topProducts.
  ///
  /// In en, this message translates to:
  /// **'Top Products'**
  String get topProducts;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmount;

  /// No description provided for @totalAmount2.
  ///
  /// In en, this message translates to:
  /// **'Total Amount:'**
  String get totalAmount2;

  /// No description provided for @totalCost.
  ///
  /// In en, this message translates to:
  /// **'Total Cost'**
  String get totalCost;

  /// No description provided for @totalCustomers.
  ///
  /// In en, this message translates to:
  /// **'Total Customers'**
  String get totalCustomers;

  /// No description provided for @totalExpenseAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Spending'**
  String get totalExpenseAmount;

  /// No description provided for @totalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Spending'**
  String get totalExpenses;

  /// No description provided for @totalItems.
  ///
  /// In en, this message translates to:
  /// **'Total Items'**
  String get totalItems;

  /// No description provided for @totalItems2.
  ///
  /// In en, this message translates to:
  /// **'Total Items:'**
  String get totalItems2;

  /// No description provided for @totalOriginalQuantity.
  ///
  /// In en, this message translates to:
  /// **'Total Original Quantity:'**
  String get totalOriginalQuantity;

  /// No description provided for @totalPurchaseCost.
  ///
  /// In en, this message translates to:
  /// **'Total Purchase Cost'**
  String get totalPurchaseCost;

  /// No description provided for @totalPurchases.
  ///
  /// In en, this message translates to:
  /// **'Total Purchases'**
  String get totalPurchases;

  /// No description provided for @totalQuantity.
  ///
  /// In en, this message translates to:
  /// **'Total Quantity'**
  String get totalQuantity;

  /// No description provided for @totalReturnAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Refund Amount'**
  String get totalReturnAmount;

  /// No description provided for @totalReturnAmount2.
  ///
  /// In en, this message translates to:
  /// **'Total Refund Amount:'**
  String get totalReturnAmount2;

  /// No description provided for @totalReturnQuantity.
  ///
  /// In en, this message translates to:
  /// **'Total Return Quantity'**
  String get totalReturnQuantity;

  /// No description provided for @totalReturns.
  ///
  /// In en, this message translates to:
  /// **'Total Returns'**
  String get totalReturns;

  /// No description provided for @totalRows.
  ///
  /// In en, this message translates to:
  /// **'Total Entries'**
  String get totalRows;

  /// No description provided for @totalSales.
  ///
  /// In en, this message translates to:
  /// **'Total Sales'**
  String get totalSales;

  /// No description provided for @totalWeightLoss.
  ///
  /// In en, this message translates to:
  /// **'Total Weight Loss'**
  String get totalWeightLoss;

  /// No description provided for @totalWeightLoss2.
  ///
  /// In en, this message translates to:
  /// **'Total Weight Loss:'**
  String get totalWeightLoss2;

  /// No description provided for @totalWeightWastage.
  ///
  /// In en, this message translates to:
  /// **'Total Weight Wastage'**
  String get totalWeightWastage;

  /// No description provided for @totalWeightWastage2.
  ///
  /// In en, this message translates to:
  /// **'Total Weight Wastage:'**
  String get totalWeightWastage2;

  /// No description provided for @transferDetails.
  ///
  /// In en, this message translates to:
  /// **'Transfer Details'**
  String get transferDetails;

  /// No description provided for @transferInformation.
  ///
  /// In en, this message translates to:
  /// **'Transfer Information'**
  String get transferInformation;

  /// No description provided for @transferItems.
  ///
  /// In en, this message translates to:
  /// **'Transfer Items'**
  String get transferItems;

  /// No description provided for @trash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trash;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @type2.
  ///
  /// In en, this message translates to:
  /// **'Type *'**
  String get type2;

  /// No description provided for @unableToLoadUsers.
  ///
  /// In en, this message translates to:
  /// **'Unable to load users'**
  String get unableToLoadUsers;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit Price'**
  String get unitPrice;

  /// No description provided for @unknownProduct.
  ///
  /// In en, this message translates to:
  /// **'Unknown Product'**
  String get unknownProduct;

  /// No description provided for @unpaidAmount.
  ///
  /// In en, this message translates to:
  /// **'Unpaid Amount'**
  String get unpaidAmount;

  /// No description provided for @unselectAll.
  ///
  /// In en, this message translates to:
  /// **'Unselect All'**
  String get unselectAll;

  /// No description provided for @updateBrand.
  ///
  /// In en, this message translates to:
  /// **'Update Brand'**
  String get updateBrand;

  /// No description provided for @updateDeposit.
  ///
  /// In en, this message translates to:
  /// **'Update Deposit'**
  String get updateDeposit;

  /// No description provided for @updateDepositCategory.
  ///
  /// In en, this message translates to:
  /// **'Update Deposit Category'**
  String get updateDepositCategory;

  /// No description provided for @updateExpense.
  ///
  /// In en, this message translates to:
  /// **'Update Expense'**
  String get updateExpense;

  /// No description provided for @updateExpenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Update Expense Category'**
  String get updateExpenseCategory;

  /// No description provided for @updateOutlet.
  ///
  /// In en, this message translates to:
  /// **'Update Branch'**
  String get updateOutlet;

  /// No description provided for @updatePaymentType.
  ///
  /// In en, this message translates to:
  /// **'Update Payment Method'**
  String get updatePaymentType;

  /// No description provided for @updateProduct.
  ///
  /// In en, this message translates to:
  /// **'Update Product'**
  String get updateProduct;

  /// No description provided for @updateProductCategory.
  ///
  /// In en, this message translates to:
  /// **'Update Product Category'**
  String get updateProductCategory;

  /// No description provided for @updatePurchase.
  ///
  /// In en, this message translates to:
  /// **'Update Purchase'**
  String get updatePurchase;

  /// No description provided for @updatePurchaseReturn.
  ///
  /// In en, this message translates to:
  /// **'Update Purchase Return'**
  String get updatePurchaseReturn;

  /// No description provided for @updateRole.
  ///
  /// In en, this message translates to:
  /// **'Update Role'**
  String get updateRole;

  /// No description provided for @updateSale.
  ///
  /// In en, this message translates to:
  /// **'Update Sale'**
  String get updateSale;

  /// No description provided for @updateSaleReturn.
  ///
  /// In en, this message translates to:
  /// **'Update Sale Return'**
  String get updateSaleReturn;

  /// No description provided for @updateUser.
  ///
  /// In en, this message translates to:
  /// **'Update User'**
  String get updateUser;

  /// No description provided for @updateWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Update Warehouse'**
  String get updateWarehouse;

  /// No description provided for @updateWeightLess.
  ///
  /// In en, this message translates to:
  /// **'Update Weight Less'**
  String get updateWeightLess;

  /// No description provided for @updateWeightWastage.
  ///
  /// In en, this message translates to:
  /// **'Update Weight Wastage'**
  String get updateWeightWastage;

  /// No description provided for @updateRoleInformationAndPermissions.
  ///
  /// In en, this message translates to:
  /// **'Update role information and permissions'**
  String get updateRoleInformationAndPermissions;

  /// No description provided for @updatedBy.
  ///
  /// In en, this message translates to:
  /// **'Updated By'**
  String get updatedBy;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @userCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'User Created Successfully!'**
  String get userCreatedSuccessfully;

  /// No description provided for @userDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'User Deleted Successfully!'**
  String get userDeletedSuccessfully;

  /// No description provided for @userDetails.
  ///
  /// In en, this message translates to:
  /// **'User Details'**
  String get userDetails;

  /// No description provided for @userProfile.
  ///
  /// In en, this message translates to:
  /// **'User Profile'**
  String get userProfile;

  /// No description provided for @userUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'User Updated Successfully'**
  String get userUpdatedSuccessfully;

  /// No description provided for @userUpdatedSuccessfully2.
  ///
  /// In en, this message translates to:
  /// **'User Updated Successfully!'**
  String get userUpdatedSuccessfully2;

  /// No description provided for @userNotAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'User not authenticated'**
  String get userNotAuthenticated;

  /// No description provided for @users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get users;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @viewBrand.
  ///
  /// In en, this message translates to:
  /// **'View Brand'**
  String get viewBrand;

  /// No description provided for @viewCollections.
  ///
  /// In en, this message translates to:
  /// **'View Collections'**
  String get viewCollections;

  /// No description provided for @viewCoupons.
  ///
  /// In en, this message translates to:
  /// **'View Coupons'**
  String get viewCoupons;

  /// No description provided for @viewDeposit.
  ///
  /// In en, this message translates to:
  /// **'View Deposit'**
  String get viewDeposit;

  /// No description provided for @viewDepositCategory.
  ///
  /// In en, this message translates to:
  /// **'View Deposit Category'**
  String get viewDepositCategory;

  /// No description provided for @viewExpense.
  ///
  /// In en, this message translates to:
  /// **'View Expense'**
  String get viewExpense;

  /// No description provided for @viewExpenseCategory.
  ///
  /// In en, this message translates to:
  /// **'View Expense Category'**
  String get viewExpenseCategory;

  /// No description provided for @viewOutlet.
  ///
  /// In en, this message translates to:
  /// **'View Branch'**
  String get viewOutlet;

  /// No description provided for @viewPaymentType.
  ///
  /// In en, this message translates to:
  /// **'View Payment Method'**
  String get viewPaymentType;

  /// No description provided for @viewProduct.
  ///
  /// In en, this message translates to:
  /// **'View Product'**
  String get viewProduct;

  /// No description provided for @viewProductCategory.
  ///
  /// In en, this message translates to:
  /// **'View Product Category'**
  String get viewProductCategory;

  /// No description provided for @viewPurchase.
  ///
  /// In en, this message translates to:
  /// **'View Purchase'**
  String get viewPurchase;

  /// No description provided for @viewRole.
  ///
  /// In en, this message translates to:
  /// **'View Role'**
  String get viewRole;

  /// No description provided for @viewSale.
  ///
  /// In en, this message translates to:
  /// **'View Sale'**
  String get viewSale;

  /// No description provided for @viewSaleReturn.
  ///
  /// In en, this message translates to:
  /// **'View Sale Return'**
  String get viewSaleReturn;

  /// No description provided for @viewStockAdjustments.
  ///
  /// In en, this message translates to:
  /// **'View Stock Corrections'**
  String get viewStockAdjustments;

  /// No description provided for @viewStockTransfers.
  ///
  /// In en, this message translates to:
  /// **'View Stock Moves'**
  String get viewStockTransfers;

  /// No description provided for @viewTaxRates.
  ///
  /// In en, this message translates to:
  /// **'View Tax Rates'**
  String get viewTaxRates;

  /// No description provided for @viewUser.
  ///
  /// In en, this message translates to:
  /// **'View User'**
  String get viewUser;

  /// No description provided for @viewWarehouse.
  ///
  /// In en, this message translates to:
  /// **'View Warehouse'**
  String get viewWarehouse;

  /// No description provided for @viewWeightLess.
  ///
  /// In en, this message translates to:
  /// **'View Weight Less'**
  String get viewWeightLess;

  /// No description provided for @viewWeightWastage.
  ///
  /// In en, this message translates to:
  /// **'View Weight Wastage'**
  String get viewWeightWastage;

  /// No description provided for @warehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get warehouse;

  /// No description provided for @warehouse2.
  ///
  /// In en, this message translates to:
  /// **'Warehouse *'**
  String get warehouse2;

  /// No description provided for @warehouseAssignment.
  ///
  /// In en, this message translates to:
  /// **'Warehouse Assignment'**
  String get warehouseAssignment;

  /// No description provided for @warehouseCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Warehouse Created Successfully!'**
  String get warehouseCreatedSuccessfully;

  /// No description provided for @warehouseDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Warehouse Deleted Successfully!'**
  String get warehouseDeletedSuccessfully;

  /// No description provided for @warehouseDetails.
  ///
  /// In en, this message translates to:
  /// **'Warehouse Details'**
  String get warehouseDetails;

  /// No description provided for @warehouseInformation.
  ///
  /// In en, this message translates to:
  /// **'Warehouse Information'**
  String get warehouseInformation;

  /// No description provided for @warehouseName.
  ///
  /// In en, this message translates to:
  /// **'Warehouse Name *'**
  String get warehouseName;

  /// No description provided for @warehouseRestoredSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Warehouse Restored Successfully!'**
  String get warehouseRestoredSuccessfully;

  /// No description provided for @warehouseUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Warehouse Updated Successfully'**
  String get warehouseUpdatedSuccessfully;

  /// No description provided for @warehouseUpdatedSuccessfully2.
  ///
  /// In en, this message translates to:
  /// **'Warehouse Updated Successfully!'**
  String get warehouseUpdatedSuccessfully2;

  /// No description provided for @warehouseIsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Warehouse is Deleted'**
  String get warehouseIsDeleted;

  /// No description provided for @warehouses.
  ///
  /// In en, this message translates to:
  /// **'Warehouses'**
  String get warehouses;

  /// No description provided for @weightLess.
  ///
  /// In en, this message translates to:
  /// **'Weight Less'**
  String get weightLess;

  /// No description provided for @weightLessDetails.
  ///
  /// In en, this message translates to:
  /// **'Weight Less Details'**
  String get weightLessDetails;

  /// No description provided for @weightLessRecords.
  ///
  /// In en, this message translates to:
  /// **'Weight Less Records'**
  String get weightLessRecords;

  /// No description provided for @weightLoss.
  ///
  /// In en, this message translates to:
  /// **'Weight Loss'**
  String get weightLoss;

  /// No description provided for @weightLoss2.
  ///
  /// In en, this message translates to:
  /// **'Weight Loss *'**
  String get weightLoss2;

  /// No description provided for @weightLossDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Weight Loss Deleted Successfully!'**
  String get weightLossDeletedSuccessfully;

  /// No description provided for @weightLossInformation.
  ///
  /// In en, this message translates to:
  /// **'Weight Loss Information'**
  String get weightLossInformation;

  /// No description provided for @weightLossItems.
  ///
  /// In en, this message translates to:
  /// **'Weight Loss Items'**
  String get weightLossItems;

  /// No description provided for @weightLossRecord.
  ///
  /// In en, this message translates to:
  /// **'Weight Loss Record'**
  String get weightLossRecord;

  /// No description provided for @weightLossRestoredSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Weight Loss Restored Successfully!'**
  String get weightLossRestoredSuccessfully;

  /// No description provided for @weightLossUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Weight Loss Updated Successfully'**
  String get weightLossUpdatedSuccessfully;

  /// No description provided for @weightLossUpdatedSuccessfully2.
  ///
  /// In en, this message translates to:
  /// **'Weight Loss Updated Successfully!'**
  String get weightLossUpdatedSuccessfully2;

  /// No description provided for @weightLossIsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Weight Loss is Deleted'**
  String get weightLossIsDeleted;

  /// No description provided for @weightWastage.
  ///
  /// In en, this message translates to:
  /// **'Wasted Weight'**
  String get weightWastage;

  /// No description provided for @weightWastage2.
  ///
  /// In en, this message translates to:
  /// **'Wasted Weight *'**
  String get weightWastage2;

  /// No description provided for @weightWastageDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Weight Wastage Deleted Successfully!'**
  String get weightWastageDeletedSuccessfully;

  /// No description provided for @weightWastageDetails.
  ///
  /// In en, this message translates to:
  /// **'Wasted Weight Details'**
  String get weightWastageDetails;

  /// No description provided for @weightWastageInformation.
  ///
  /// In en, this message translates to:
  /// **'Wasted Weight Details'**
  String get weightWastageInformation;

  /// No description provided for @weightWastageItems.
  ///
  /// In en, this message translates to:
  /// **'Wasted Items'**
  String get weightWastageItems;

  /// No description provided for @weightWastageRecord.
  ///
  /// In en, this message translates to:
  /// **'Wasted Weight Record'**
  String get weightWastageRecord;

  /// No description provided for @weightWastageRecords.
  ///
  /// In en, this message translates to:
  /// **'Wasted Weight Records'**
  String get weightWastageRecords;

  /// No description provided for @weightWastageRestoredSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Weight Wastage Restored Successfully!'**
  String get weightWastageRestoredSuccessfully;

  /// No description provided for @weightWastageUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Weight Wastage Updated Successfully'**
  String get weightWastageUpdatedSuccessfully;

  /// No description provided for @weightWastageUpdatedSuccessfully2.
  ///
  /// In en, this message translates to:
  /// **'Weight Wastage Updated Successfully!'**
  String get weightWastageUpdatedSuccessfully2;

  /// No description provided for @weightWastageIsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Weight Wastage is Deleted'**
  String get weightWastageIsDeleted;

  /// No description provided for @weightLossCannotExceedOriginalQuantity.
  ///
  /// In en, this message translates to:
  /// **'Weight loss cannot exceed original quantity'**
  String get weightLossCannotExceedOriginalQuantity;

  /// No description provided for @weightLossMustBeGreaterThan0.
  ///
  /// In en, this message translates to:
  /// **'Weight loss must be greater than 0'**
  String get weightLossMustBeGreaterThan0;

  /// No description provided for @weightLossRecordedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Weight loss recorded successfully'**
  String get weightLossRecordedSuccessfully;

  /// No description provided for @weightWastageCannotExceedOriginalQuantity.
  ///
  /// In en, this message translates to:
  /// **'Weight wastage cannot exceed original quantity'**
  String get weightWastageCannotExceedOriginalQuantity;

  /// No description provided for @weightWastageMustBeGreaterThan0.
  ///
  /// In en, this message translates to:
  /// **'Weight wastage must be greater than 0'**
  String get weightWastageMustBeGreaterThan0;

  /// No description provided for @weightWastageRecordedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Weight wastage recorded successfully'**
  String get weightWastageRecordedSuccessfully;

  /// No description provided for @yyyyMmDd.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get yyyyMmDd;

  /// No description provided for @youCanStillUpdateOtherFields.
  ///
  /// In en, this message translates to:
  /// **'You can still update other fields.'**
  String get youCanStillUpdateOtherFields;

  /// No description provided for @youDonTHaveAnyPermissionsAssignedYet.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any permissions assigned yet'**
  String get youDonTHaveAnyPermissionsAssignedYet;

  /// No description provided for @eGSummer20.
  ///
  /// In en, this message translates to:
  /// **'e.g. SUMMER20'**
  String get eGSummer20;

  /// No description provided for @eGVatGst.
  ///
  /// In en, this message translates to:
  /// **'e.g. VAT, GST'**
  String get eGVatGst;

  /// No description provided for @eG90.
  ///
  /// In en, this message translates to:
  /// **'e.g., 90'**
  String get eG90;

  /// No description provided for @eGCashCreditCardBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'e.g., Cash, Credit Card, Bank Transfer'**
  String get eGCashCreditCardBankTransfer;

  /// No description provided for @lossExceeds30OfOriginalQuantity.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Loss exceeds 30% of original quantity'**
  String get lossExceeds30OfOriginalQuantity;

  /// No description provided for @wastageExceeds30OfOriginalQuantity.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Wastage exceeds 30% of original quantity'**
  String get wastageExceeds30OfOriginalQuantity;

  /// No description provided for @thisActionCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get thisActionCannotBeUndone;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @userInformation.
  ///
  /// In en, this message translates to:
  /// **'User Information'**
  String get userInformation;

  /// No description provided for @noRolesAssigned.
  ///
  /// In en, this message translates to:
  /// **'No roles assigned'**
  String get noRolesAssigned;

  /// No description provided for @quickPosCounter.
  ///
  /// In en, this message translates to:
  /// **'Quick Checkout'**
  String get quickPosCounter;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @quickRegisterCustomer.
  ///
  /// In en, this message translates to:
  /// **'Quick Add Customer'**
  String get quickRegisterCustomer;

  /// No description provided for @quickAddCustomer.
  ///
  /// In en, this message translates to:
  /// **'Quick Add Customer'**
  String get quickAddCustomer;

  /// No description provided for @customerNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Customer Name *'**
  String get customerNameRequired;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @saveCustomer.
  ///
  /// In en, this message translates to:
  /// **'Save Customer'**
  String get saveCustomer;

  /// No description provided for @customerNameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Customer name is required'**
  String get customerNameIsRequired;

  /// No description provided for @customerCreatedAndSelected.
  ///
  /// In en, this message translates to:
  /// **'Customer created & selected!'**
  String get customerCreatedAndSelected;

  /// No description provided for @failedToAddCustomer.
  ///
  /// In en, this message translates to:
  /// **'Failed to add customer'**
  String get failedToAddCustomer;

  /// No description provided for @cartIsEmptyTapItems.
  ///
  /// In en, this message translates to:
  /// **'Cart is empty. Tap items to add to cart.'**
  String get cartIsEmptyTapItems;

  /// No description provided for @fastPosCheckout.
  ///
  /// In en, this message translates to:
  /// **'Quick Checkout'**
  String get fastPosCheckout;

  /// No description provided for @totalAmountDue.
  ///
  /// In en, this message translates to:
  /// **'Total Amount Due:'**
  String get totalAmountDue;

  /// No description provided for @receivedAmount.
  ///
  /// In en, this message translates to:
  /// **'Received Amount (৳)'**
  String get receivedAmount;

  /// No description provided for @changeToGiveBack.
  ///
  /// In en, this message translates to:
  /// **'Change to Give Back:'**
  String get changeToGiveBack;

  /// No description provided for @completeSaleAndGenerateReceipt.
  ///
  /// In en, this message translates to:
  /// **'Complete Sale & Generate Receipt'**
  String get completeSaleAndGenerateReceipt;

  /// No description provided for @pleaseSelectOutletBeforeSale.
  ///
  /// In en, this message translates to:
  /// **'Please select a branch before completing the sale.'**
  String get pleaseSelectOutletBeforeSale;

  /// No description provided for @saleCompletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Sale Completed Successfully!'**
  String get saleCompletedSuccessfully;

  /// No description provided for @checkoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Checkout Failed'**
  String get checkoutFailed;

  /// No description provided for @ref.
  ///
  /// In en, this message translates to:
  /// **'Ref:'**
  String get ref;

  /// No description provided for @receiptOptions.
  ///
  /// In en, this message translates to:
  /// **'Receipt Options'**
  String get receiptOptions;

  /// No description provided for @print.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get print;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @skipDone.
  ///
  /// In en, this message translates to:
  /// **'Skip — Done'**
  String get skipDone;

  /// No description provided for @printerNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Printer not available'**
  String get printerNotAvailable;

  /// No description provided for @savedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to'**
  String get savedTo;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get downloadFailed;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Share failed'**
  String get shareFailed;

  /// No description provided for @emailFailed.
  ///
  /// In en, this message translates to:
  /// **'Email failed'**
  String get emailFailed;

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart;

  /// No description provided for @clearCart.
  ///
  /// In en, this message translates to:
  /// **'Clear Cart'**
  String get clearCart;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @yourCartIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get yourCartIsEmpty;

  /// No description provided for @tapProductsToAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Tap products to add to cart'**
  String get tapProductsToAddToCart;

  /// No description provided for @each.
  ///
  /// In en, this message translates to:
  /// **'each'**
  String get each;

  /// No description provided for @totalPayable.
  ///
  /// In en, this message translates to:
  /// **'Total Payable:'**
  String get totalPayable;

  /// No description provided for @proceedToCheckout.
  ///
  /// In en, this message translates to:
  /// **'PROCEED TO CHECKOUT'**
  String get proceedToCheckout;

  /// No description provided for @payAndCheckout.
  ///
  /// In en, this message translates to:
  /// **'PAY & CHECKOUT'**
  String get payAndCheckout;

  /// No description provided for @noProductsAvailableAtOutlet.
  ///
  /// In en, this message translates to:
  /// **'No products available at this branch'**
  String get noProductsAvailableAtOutlet;

  /// No description provided for @noMobile.
  ///
  /// In en, this message translates to:
  /// **'No Mobile Number'**
  String get noMobile;

  /// No description provided for @pos.
  ///
  /// In en, this message translates to:
  /// **'Sales Counter'**
  String get pos;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @enterRegisteredEmailInstructions.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered email address to receive password reset instructions.'**
  String get enterRegisteredEmailInstructions;

  /// No description provided for @sendInstructions.
  ///
  /// In en, this message translates to:
  /// **'Send Instructions'**
  String get sendInstructions;

  /// No description provided for @pleaseEnterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get pleaseEnterValidEmail;

  /// No description provided for @resetInstructionsSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for the email, password reset instructions have been sent.'**
  String get resetInstructionsSent;

  /// No description provided for @pleaseEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter email'**
  String get pleaseEnterEmail;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get invalidEmail;

  /// No description provided for @pleaseEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter password'**
  String get pleaseEnterPassword;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing In...'**
  String get signingIn;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @createNewShop.
  ///
  /// In en, this message translates to:
  /// **'New here? Create your shop'**
  String get createNewShop;

  /// No description provided for @createYourShopTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your shop'**
  String get createYourShopTitle;

  /// No description provided for @createYourShopSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set up the business and the owner account that runs it.'**
  String get createYourShopSubtitle;

  /// No description provided for @businessName.
  ///
  /// In en, this message translates to:
  /// **'Business Name'**
  String get businessName;

  /// No description provided for @pleaseEnterBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your business name'**
  String get pleaseEnterBusinessName;

  /// No description provided for @businessNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Business name must be 200 characters or fewer'**
  String get businessNameTooLong;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your Name'**
  String get yourName;

  /// No description provided for @pleaseEnterYourName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get pleaseEnterYourName;

  /// No description provided for @nameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name must be 100 characters or fewer'**
  String get nameTooLong;

  /// No description provided for @pleaseEnterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number'**
  String get pleaseEnterPhoneNumber;

  /// No description provided for @invalidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number'**
  String get invalidPhoneNumber;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordMinLength;

  /// No description provided for @passwordUppercase.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one uppercase letter'**
  String get passwordUppercase;

  /// No description provided for @passwordLowercase.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one lowercase letter'**
  String get passwordLowercase;

  /// No description provided for @passwordNumber.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one number'**
  String get passwordNumber;

  /// No description provided for @passwordTooLong.
  ///
  /// In en, this message translates to:
  /// **'Password must be 100 characters or fewer'**
  String get passwordTooLong;

  /// No description provided for @pleaseConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get pleaseConfirmPassword;

  /// No description provided for @creatingShop.
  ///
  /// In en, this message translates to:
  /// **'Creating Shop...'**
  String get creatingShop;

  /// No description provided for @createShop.
  ///
  /// In en, this message translates to:
  /// **'Create Shop'**
  String get createShop;

  /// No description provided for @alreadyHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get alreadyHaveAnAccount;

  /// No description provided for @configurations.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get configurations;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettings;

  /// No description provided for @notificationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose which alerts you want on this phone.'**
  String get notificationSubtitle;

  /// No description provided for @notificationIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose the alerts you want to receive on this phone. Turn an alert on to see a preview.'**
  String get notificationIntro;

  /// No description provided for @localNotificationNote.
  ///
  /// In en, this message translates to:
  /// **'These alerts appear on your phone, even without an internet connection.'**
  String get localNotificationNote;

  /// No description provided for @lowStockDesc.
  ///
  /// In en, this message translates to:
  /// **'Get an alert when a product is running low.'**
  String get lowStockDesc;

  /// No description provided for @lowStockThresholdLabel.
  ///
  /// In en, this message translates to:
  /// **'Alert when stock falls below (units)'**
  String get lowStockThresholdLabel;

  /// No description provided for @dailySummary.
  ///
  /// In en, this message translates to:
  /// **'Daily Sales Summary'**
  String get dailySummary;

  /// No description provided for @dailySummaryDesc.
  ///
  /// In en, this message translates to:
  /// **'Get a daily summary of sales and orders at closing time.'**
  String get dailySummaryDesc;

  /// No description provided for @paymentDueAlerts.
  ///
  /// In en, this message translates to:
  /// **'Payment Due Reminder'**
  String get paymentDueAlerts;

  /// No description provided for @paymentDueDesc.
  ///
  /// In en, this message translates to:
  /// **'Get a reminder when a customer has an unpaid amount.'**
  String get paymentDueDesc;

  /// No description provided for @newSaleAlerts.
  ///
  /// In en, this message translates to:
  /// **'New Sale Alert'**
  String get newSaleAlerts;

  /// No description provided for @newSaleDesc.
  ///
  /// In en, this message translates to:
  /// **'Get an alert whenever a sale is completed at checkout.'**
  String get newSaleDesc;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update Available!'**
  String get updateAvailable;

  /// No description provided for @newVersionAvailable.
  ///
  /// In en, this message translates to:
  /// **'A new version of ShopAide ({version}) is available.'**
  String newVersionAvailable(Object version);

  /// No description provided for @whatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s New:'**
  String get whatsNew;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update Now'**
  String get updateNow;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @appIsUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Your app is up to date ({version})'**
  String appIsUpToDate(Object version);

  /// No description provided for @confirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get confirmDeleteTitle;

  /// No description provided for @confirmRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore record?'**
  String get confirmRestoreTitle;

  /// No description provided for @confirmDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This item will be permanently deleted. This action cannot be undone.'**
  String get confirmDeleteBody;

  /// No description provided for @confirmRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'This record will be restored.'**
  String get confirmRestoreBody;

  /// No description provided for @yesDelete.
  ///
  /// In en, this message translates to:
  /// **'Yes, Delete'**
  String get yesDelete;

  /// No description provided for @yesRestore.
  ///
  /// In en, this message translates to:
  /// **'Yes, Restore'**
  String get yesRestore;

  /// No description provided for @noCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get noCancel;

  /// No description provided for @deleteProduct.
  ///
  /// In en, this message translates to:
  /// **'Delete Product'**
  String get deleteProduct;

  /// No description provided for @deleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Delete Category'**
  String get deleteCategory;

  /// No description provided for @deleteBrand.
  ///
  /// In en, this message translates to:
  /// **'Delete Brand'**
  String get deleteBrand;

  /// No description provided for @deleteUser.
  ///
  /// In en, this message translates to:
  /// **'Delete User'**
  String get deleteUser;

  /// No description provided for @deleteWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Delete Warehouse'**
  String get deleteWarehouse;

  /// No description provided for @deleteSale.
  ///
  /// In en, this message translates to:
  /// **'Delete Sale'**
  String get deleteSale;

  /// No description provided for @deletePurchase.
  ///
  /// In en, this message translates to:
  /// **'Delete Purchase'**
  String get deletePurchase;

  /// No description provided for @deleteExpense.
  ///
  /// In en, this message translates to:
  /// **'Delete Expense'**
  String get deleteExpense;

  /// No description provided for @deleteDeposit.
  ///
  /// In en, this message translates to:
  /// **'Delete Deposit'**
  String get deleteDeposit;

  /// No description provided for @deleteOutlet.
  ///
  /// In en, this message translates to:
  /// **'Delete Branch'**
  String get deleteOutlet;

  /// No description provided for @deletePaymentType.
  ///
  /// In en, this message translates to:
  /// **'Delete Payment Method'**
  String get deletePaymentType;

  /// No description provided for @deleteRole.
  ///
  /// In en, this message translates to:
  /// **'Delete Role'**
  String get deleteRole;

  /// No description provided for @restoreUser.
  ///
  /// In en, this message translates to:
  /// **'Restore User'**
  String get restoreUser;

  /// No description provided for @restoreWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Restore Warehouse'**
  String get restoreWarehouse;

  /// No description provided for @restorePaymentType.
  ///
  /// In en, this message translates to:
  /// **'Restore Payment Method'**
  String get restorePaymentType;

  /// No description provided for @updateCategory.
  ///
  /// In en, this message translates to:
  /// **'Update Category'**
  String get updateCategory;

  /// No description provided for @posFeedbackSettings.
  ///
  /// In en, this message translates to:
  /// **'Checkout Vibration and Sound'**
  String get posFeedbackSettings;

  /// No description provided for @posHapticTitle.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get posHapticTitle;

  /// No description provided for @posHapticDesc.
  ///
  /// In en, this message translates to:
  /// **'Vibrate when you scan or add a product to the cart.'**
  String get posHapticDesc;

  /// No description provided for @posSoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get posSoundTitle;

  /// No description provided for @posSoundDesc.
  ///
  /// In en, this message translates to:
  /// **'Play a beep when you scan or add a product to the cart.'**
  String get posSoundDesc;

  /// No description provided for @posFeedbackIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose whether the app vibrates or makes a sound when you scan or add products to the cart.'**
  String get posFeedbackIntro;

  /// No description provided for @alreadyUsingShopAideQuestion.
  ///
  /// In en, this message translates to:
  /// **'Do you already use ShopAide?'**
  String get alreadyUsingShopAideQuestion;

  /// No description provided for @welcomeLoginButtonTitle.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get welcomeLoginButtonTitle;

  /// No description provided for @welcomeLoginButtonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get welcomeLoginButtonSubtitle;

  /// No description provided for @welcomeRegisterButtonTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an Account'**
  String get welcomeRegisterButtonTitle;

  /// No description provided for @welcomeRegisterButtonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'I\'m new to ShopAide'**
  String get welcomeRegisterButtonSubtitle;

  /// No description provided for @quickActionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your most-used daily actions'**
  String get quickActionsSubtitle;

  /// No description provided for @actionAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Add Product'**
  String get actionAddProduct;

  /// No description provided for @actionAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get actionAddCategory;

  /// No description provided for @actionAddBrand.
  ///
  /// In en, this message translates to:
  /// **'Add Brand'**
  String get actionAddBrand;

  /// No description provided for @actionAddPurchase.
  ///
  /// In en, this message translates to:
  /// **'Add Purchase'**
  String get actionAddPurchase;

  /// No description provided for @actionAddSale.
  ///
  /// In en, this message translates to:
  /// **'Add Sale'**
  String get actionAddSale;

  /// No description provided for @actionViewProduct.
  ///
  /// In en, this message translates to:
  /// **'View Product'**
  String get actionViewProduct;

  /// No description provided for @actionViewCategory.
  ///
  /// In en, this message translates to:
  /// **'View Category'**
  String get actionViewCategory;

  /// No description provided for @actionViewBrand.
  ///
  /// In en, this message translates to:
  /// **'View Brand'**
  String get actionViewBrand;

  /// No description provided for @actionViewPurchase.
  ///
  /// In en, this message translates to:
  /// **'View Purchase'**
  String get actionViewPurchase;

  /// No description provided for @actionViewSale.
  ///
  /// In en, this message translates to:
  /// **'View Sale'**
  String get actionViewSale;

  /// No description provided for @showAllActions.
  ///
  /// In en, this message translates to:
  /// **'Show All'**
  String get showAllActions;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show Less'**
  String get showLess;

  /// No description provided for @top5Actions.
  ///
  /// In en, this message translates to:
  /// **'Top 5 Actions'**
  String get top5Actions;

  /// No description provided for @tenActions.
  ///
  /// In en, this message translates to:
  /// **'10 Actions'**
  String get tenActions;

  /// No description provided for @setupGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Up Your Shop in 5 Easy Steps'**
  String get setupGuideTitle;

  /// No description provided for @setupGuideProgress.
  ///
  /// In en, this message translates to:
  /// **'{completed} of 5 steps completed'**
  String setupGuideProgress(Object completed);

  /// No description provided for @setupStep1Title.
  ///
  /// In en, this message translates to:
  /// **'1. Add a Category'**
  String get setupStep1Title;

  /// No description provided for @setupStep1Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Create categories to group your products'**
  String get setupStep1Subtitle;

  /// No description provided for @setupStep2Title.
  ///
  /// In en, this message translates to:
  /// **'2. Add a Brand'**
  String get setupStep2Title;

  /// No description provided for @setupStep2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Add the company or brand name for your products'**
  String get setupStep2Subtitle;

  /// No description provided for @setupStep3Title.
  ///
  /// In en, this message translates to:
  /// **'3. Add a Product'**
  String get setupStep3Title;

  /// No description provided for @setupStep3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the product name, purchase price and selling price'**
  String get setupStep3Subtitle;

  /// No description provided for @setupStep4Title.
  ///
  /// In en, this message translates to:
  /// **'4. Buy Stock'**
  String get setupStep4Title;

  /// No description provided for @setupStep4Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Add the products you have bought for your shop'**
  String get setupStep4Subtitle;

  /// No description provided for @setupStep5Title.
  ///
  /// In en, this message translates to:
  /// **'5. Make Your First Sale'**
  String get setupStep5Title;

  /// No description provided for @setupStep5Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Sell a product and give the customer a receipt'**
  String get setupStep5Subtitle;

  /// No description provided for @stepCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed ✓'**
  String get stepCompleted;

  /// No description provided for @completePreviousStepFirst.
  ///
  /// In en, this message translates to:
  /// **'Please complete the previous step first'**
  String get completePreviousStepFirst;

  /// No description provided for @startAction.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startAction;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @dismissSetupGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Close the Setup Guide?'**
  String get dismissSetupGuideTitle;

  /// No description provided for @dismissSetupGuideMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to close the setup guide for now?'**
  String get dismissSetupGuideMessage;

  /// No description provided for @yesDismiss.
  ///
  /// In en, this message translates to:
  /// **'Yes, Dismiss'**
  String get yesDismiss;

  /// No description provided for @noKeep.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get noKeep;

  /// No description provided for @subscriptionProfessional.
  ///
  /// In en, this message translates to:
  /// **'Professional Plan'**
  String get subscriptionProfessional;

  /// No description provided for @subscriptionFree.
  ///
  /// In en, this message translates to:
  /// **'Free Starter Plan'**
  String get subscriptionFree;

  /// No description provided for @poweredBy.
  ///
  /// In en, this message translates to:
  /// **'Powered by '**
  String get poweredBy;

  /// No description provided for @allRightsReserved.
  ///
  /// In en, this message translates to:
  /// **'© 2026 All Rights Reserved'**
  String get allRightsReserved;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get noInternetConnection;

  /// No description provided for @noInternetHelpTip.
  ///
  /// In en, this message translates to:
  /// **'Check your Wi-Fi or mobile data and try again.'**
  String get noInternetHelpTip;

  /// No description provided for @checkingConnection.
  ///
  /// In en, this message translates to:
  /// **'Checking connection...'**
  String get checkingConnection;

  /// No description provided for @connectionRestored.
  ///
  /// In en, this message translates to:
  /// **'Internet connection restored!'**
  String get connectionRestored;

  /// No description provided for @createCategory.
  ///
  /// In en, this message translates to:
  /// **'Create Category'**
  String get createCategory;

  /// No description provided for @creatingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Creating...'**
  String get creatingEllipsis;

  /// No description provided for @savingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get savingEllipsis;

  /// No description provided for @createBrand.
  ///
  /// In en, this message translates to:
  /// **'Create Brand'**
  String get createBrand;

  /// No description provided for @createProduct.
  ///
  /// In en, this message translates to:
  /// **'Create Product'**
  String get createProduct;

  /// No description provided for @createPurchase.
  ///
  /// In en, this message translates to:
  /// **'Create Purchase'**
  String get createPurchase;

  /// No description provided for @createSale.
  ///
  /// In en, this message translates to:
  /// **'Create Sale'**
  String get createSale;

  /// No description provided for @noProductCategoriesFound.
  ///
  /// In en, this message translates to:
  /// **'No Product Categories Found'**
  String get noProductCategoriesFound;

  /// No description provided for @noDeletedCategoriesFound.
  ///
  /// In en, this message translates to:
  /// **'No Deleted Categories Found'**
  String get noDeletedCategoriesFound;

  /// No description provided for @noDeletedCategoriesToShow.
  ///
  /// In en, this message translates to:
  /// **'There are no deleted categories to show'**
  String get noDeletedCategoriesToShow;

  /// No description provided for @createYourFirstProductCategoryToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Add your first product category to get started'**
  String get createYourFirstProductCategoryToGetStarted;

  /// No description provided for @noDeletedProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No Deleted Products Found'**
  String get noDeletedProductsFound;

  /// No description provided for @noDeletedProductsMatchSearch.
  ///
  /// In en, this message translates to:
  /// **'No deleted products match your search.'**
  String get noDeletedProductsMatchSearch;

  /// No description provided for @noProductsMatchSearch.
  ///
  /// In en, this message translates to:
  /// **'No products match your search.'**
  String get noProductsMatchSearch;

  /// No description provided for @noDeletedProductsToShow.
  ///
  /// In en, this message translates to:
  /// **'There are no deleted products to show'**
  String get noDeletedProductsToShow;

  /// No description provided for @tryDifferentSearchTerm.
  ///
  /// In en, this message translates to:
  /// **'Try another search.'**
  String get tryDifferentSearchTerm;

  /// No description provided for @createYourFirstProductToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Add your first product to get started'**
  String get createYourFirstProductToGetStarted;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear Search'**
  String get clearSearch;

  /// No description provided for @noPurchasesFound.
  ///
  /// In en, this message translates to:
  /// **'No Purchases Found'**
  String get noPurchasesFound;

  /// No description provided for @noDeletedPurchasesFound.
  ///
  /// In en, this message translates to:
  /// **'No Deleted Purchases Found'**
  String get noDeletedPurchasesFound;

  /// No description provided for @noDeletedPurchasesToShow.
  ///
  /// In en, this message translates to:
  /// **'There are no deleted purchases to show'**
  String get noDeletedPurchasesToShow;

  /// No description provided for @createYourFirstPurchaseToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Add your first purchase to get started'**
  String get createYourFirstPurchaseToGetStarted;

  /// No description provided for @noSalesFound.
  ///
  /// In en, this message translates to:
  /// **'No Sales Found'**
  String get noSalesFound;

  /// No description provided for @noDeletedSalesFound.
  ///
  /// In en, this message translates to:
  /// **'No Deleted Sales Found'**
  String get noDeletedSalesFound;

  /// No description provided for @noDeletedSalesToShow.
  ///
  /// In en, this message translates to:
  /// **'There are no deleted sales to show'**
  String get noDeletedSalesToShow;

  /// No description provided for @createYourFirstSaleToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Record your first sale to get started'**
  String get createYourFirstSaleToGetStarted;

  /// No description provided for @noDeletedBrandsFound.
  ///
  /// In en, this message translates to:
  /// **'No Deleted Brands Found'**
  String get noDeletedBrandsFound;

  /// No description provided for @noDeletedBrandsToShow.
  ///
  /// In en, this message translates to:
  /// **'There are no deleted brands to show'**
  String get noDeletedBrandsToShow;

  /// No description provided for @paymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment Status'**
  String get paymentStatus;

  /// No description provided for @paymentStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'PAID IN FULL'**
  String get paymentStatusPaid;

  /// No description provided for @paymentStatusPartial.
  ///
  /// In en, this message translates to:
  /// **'PARTLY PAID'**
  String get paymentStatusPartial;

  /// No description provided for @paymentStatusUnpaid.
  ///
  /// In en, this message translates to:
  /// **'UNPAID'**
  String get paymentStatusUnpaid;

  /// No description provided for @paidAmountWithCurrency.
  ///
  /// In en, this message translates to:
  /// **'Paid Amount (৳)'**
  String get paidAmountWithCurrency;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @autoGeneratedCouponHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank to auto-generate (e.g. COUP-XXXX)'**
  String get autoGeneratedCouponHint;

  /// No description provided for @autoGeneratedIfBlank.
  ///
  /// In en, this message translates to:
  /// **'Auto-generated if left blank'**
  String get autoGeneratedIfBlank;

  /// No description provided for @couponCodeOptional.
  ///
  /// In en, this message translates to:
  /// **'Coupon Code (Optional)'**
  String get couponCodeOptional;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hidePassword;

  /// No description provided for @optionalLeaveBlankToSkip.
  ///
  /// In en, this message translates to:
  /// **'Optional - leave this blank to skip'**
  String get optionalLeaveBlankToSkip;

  /// No description provided for @quickReasons.
  ///
  /// In en, this message translates to:
  /// **'Common Reasons'**
  String get quickReasons;

  /// No description provided for @reasonDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get reasonDamaged;

  /// No description provided for @reasonExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get reasonExpired;

  /// No description provided for @reasonFoundStock.
  ///
  /// In en, this message translates to:
  /// **'Extra Stock Found'**
  String get reasonFoundStock;

  /// No description provided for @reasonStockCount.
  ///
  /// In en, this message translates to:
  /// **'Stock Count Difference'**
  String get reasonStockCount;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get showPassword;

  /// No description provided for @unknownSupplier.
  ///
  /// In en, this message translates to:
  /// **'Unknown Supplier'**
  String get unknownSupplier;

  /// No description provided for @unknownSupplierDefault.
  ///
  /// In en, this message translates to:
  /// **'Unknown Supplier (Default)'**
  String get unknownSupplierDefault;

  /// No description provided for @walkInCustomer.
  ///
  /// In en, this message translates to:
  /// **'General Customer'**
  String get walkInCustomer;

  /// No description provided for @walkInCustomerDefault.
  ///
  /// In en, this message translates to:
  /// **'General Customer (Default)'**
  String get walkInCustomerDefault;

  /// No description provided for @toWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Destination Warehouse'**
  String get toWarehouse;

  /// No description provided for @pleaseSelectADestinationWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Please select where to move the stock.'**
  String get pleaseSelectADestinationWarehouse;

  /// No description provided for @sourceAndDestinationCannotBeSame.
  ///
  /// In en, this message translates to:
  /// **'Choose two different warehouses.'**
  String get sourceAndDestinationCannotBeSame;

  /// No description provided for @uniqueProductCodeAutoGenerated.
  ///
  /// In en, this message translates to:
  /// **'A unique product code will be created automatically.'**
  String get uniqueProductCodeAutoGenerated;

  /// No description provided for @showAdvancedOptions.
  ///
  /// In en, this message translates to:
  /// **'Show More Options (Brand, Barcode, Status, Description...)'**
  String get showAdvancedOptions;

  /// No description provided for @hideAdvancedOptions.
  ///
  /// In en, this message translates to:
  /// **'Hide Extra Options'**
  String get hideAdvancedOptions;

  /// No description provided for @addNewCategory.
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get addNewCategory;

  /// No description provided for @addNewBrandBtn.
  ///
  /// In en, this message translates to:
  /// **'New Brand'**
  String get addNewBrandBtn;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @categoryCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Category Created Successfully!'**
  String get categoryCreatedSuccessfully;

  /// No description provided for @productNameCannotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Product name is required.'**
  String get productNameCannotBeEmpty;

  /// No description provided for @pleaseSelectACategory.
  ///
  /// In en, this message translates to:
  /// **'Category is required. Please select a category.'**
  String get pleaseSelectACategory;

  /// No description provided for @pleaseSelectStatus.
  ///
  /// In en, this message translates to:
  /// **'Please select status'**
  String get pleaseSelectStatus;

  /// No description provided for @selectOutletFirst.
  ///
  /// In en, this message translates to:
  /// **'Select a Branch First'**
  String get selectOutletFirst;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get thisWeek;

  /// No description provided for @lastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last Week'**
  String get lastWeek;

  /// No description provided for @lastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last Month'**
  String get lastMonth;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get thisYear;

  /// No description provided for @customDateRange.
  ///
  /// In en, this message translates to:
  /// **'Choose Dates'**
  String get customDateRange;

  /// No description provided for @moreFilters.
  ///
  /// In en, this message translates to:
  /// **'More Filters'**
  String get moreFilters;

  /// No description provided for @hideFilters.
  ///
  /// In en, this message translates to:
  /// **'Hide Filters'**
  String get hideFilters;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @viewItems.
  ///
  /// In en, this message translates to:
  /// **'View Items'**
  String get viewItems;

  /// No description provided for @hideItems.
  ///
  /// In en, this message translates to:
  /// **'Hide Items'**
  String get hideItems;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @customerId.
  ///
  /// In en, this message translates to:
  /// **'Customer ID'**
  String get customerId;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @statusUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get statusUnpaid;

  /// No description provided for @statusDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get statusDue;

  /// No description provided for @costOfGoodsSold.
  ///
  /// In en, this message translates to:
  /// **'Cost of Sold Products'**
  String get costOfGoodsSold;

  /// No description provided for @operatingExpenses.
  ///
  /// In en, this message translates to:
  /// **'Business Expenses'**
  String get operatingExpenses;

  /// No description provided for @margin.
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get margin;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @depositsOtherIncome.
  ///
  /// In en, this message translates to:
  /// **'Deposits (Other Income)'**
  String get depositsOtherIncome;

  /// No description provided for @depositsNote.
  ///
  /// In en, this message translates to:
  /// **'Deposits such as owner contributions and loans are shown separately. They are not included in profit.'**
  String get depositsNote;

  /// No description provided for @lessSaleReturns.
  ///
  /// In en, this message translates to:
  /// **'Less: Sale Returns'**
  String get lessSaleReturns;

  /// No description provided for @viewMovements.
  ///
  /// In en, this message translates to:
  /// **'View Stock Changes'**
  String get viewMovements;

  /// No description provided for @hideMovements.
  ///
  /// In en, this message translates to:
  /// **'Hide Stock Changes'**
  String get hideMovements;

  /// No description provided for @minStockLevel.
  ///
  /// In en, this message translates to:
  /// **'Minimum Stock'**
  String get minStockLevel;

  /// No description provided for @totalStockUnits.
  ///
  /// In en, this message translates to:
  /// **'Total Stock Quantity'**
  String get totalStockUnits;

  /// No description provided for @unsoldStock.
  ///
  /// In en, this message translates to:
  /// **'Unsold Stock'**
  String get unsoldStock;

  /// No description provided for @totalIn.
  ///
  /// In en, this message translates to:
  /// **'Total In'**
  String get totalIn;

  /// No description provided for @totalOut.
  ///
  /// In en, this message translates to:
  /// **'Total Out'**
  String get totalOut;

  /// No description provided for @netMovement.
  ///
  /// In en, this message translates to:
  /// **'Net Stock Change'**
  String get netMovement;

  /// No description provided for @tableView.
  ///
  /// In en, this message translates to:
  /// **'Table View'**
  String get tableView;

  /// No description provided for @cardView.
  ///
  /// In en, this message translates to:
  /// **'Card View'**
  String get cardView;

  /// No description provided for @couldNotOpenPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Could not open the Privacy Policy.'**
  String get couldNotOpenPrivacyPolicy;

  /// No description provided for @requestAccountDeletion.
  ///
  /// In en, this message translates to:
  /// **'Request to Delete Account'**
  String get requestAccountDeletion;

  /// No description provided for @userRestoredSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'User restored successfully.'**
  String get userRestoredSuccessfully;

  /// No description provided for @passwordResetGiveNew.
  ///
  /// In en, this message translates to:
  /// **'Password reset. Share the new password with the user.'**
  String get passwordResetGiveNew;

  /// No description provided for @searchByPurchaseReference.
  ///
  /// In en, this message translates to:
  /// **'Search by purchase reference'**
  String get searchByPurchaseReference;

  /// No description provided for @searchByReferenceOrSaleReference.
  ///
  /// In en, this message translates to:
  /// **'Search by reference or sale reference'**
  String get searchByReferenceOrSaleReference;

  /// No description provided for @searchByCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Search by category name'**
  String get searchByCategoryName;

  /// No description provided for @searchByCategoryNameOrCode.
  ///
  /// In en, this message translates to:
  /// **'Search by category name or code'**
  String get searchByCategoryNameOrCode;

  /// No description provided for @searchByReferenceOrWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Search by reference or warehouse'**
  String get searchByReferenceOrWarehouse;

  /// No description provided for @searchByReferenceWarehouseOrOutlet.
  ///
  /// In en, this message translates to:
  /// **'Search by reference, warehouse or branch'**
  String get searchByReferenceWarehouseOrOutlet;

  /// No description provided for @searchByExpenseNameOrCategory.
  ///
  /// In en, this message translates to:
  /// **'Search by expense name or category'**
  String get searchByExpenseNameOrCategory;

  /// No description provided for @searchByPaymentTypeName.
  ///
  /// In en, this message translates to:
  /// **'Search by payment method name'**
  String get searchByPaymentTypeName;

  /// No description provided for @searchByOutletNameCityOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Search by branch name, city or email'**
  String get searchByOutletNameCityOrEmail;

  /// No description provided for @searchByWarehouseNameCityOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Search by warehouse name, city or email'**
  String get searchByWarehouseNameCityOrEmail;

  /// No description provided for @searchByReferenceOrSoldBy.
  ///
  /// In en, this message translates to:
  /// **'Search by reference or sold by'**
  String get searchByReferenceOrSoldBy;

  /// No description provided for @searchByCouponCode.
  ///
  /// In en, this message translates to:
  /// **'Search by coupon code'**
  String get searchByCouponCode;

  /// No description provided for @searchByTaxRateName.
  ///
  /// In en, this message translates to:
  /// **'Search by tax rate name'**
  String get searchByTaxRateName;

  /// No description provided for @searchByBrandNameOrCode.
  ///
  /// In en, this message translates to:
  /// **'Search by brand name or code'**
  String get searchByBrandNameOrCode;

  /// No description provided for @searchByRoleName.
  ///
  /// In en, this message translates to:
  /// **'Search by role name'**
  String get searchByRoleName;

  /// No description provided for @searchByDepositNameOrCategory.
  ///
  /// In en, this message translates to:
  /// **'Search by deposit name or category'**
  String get searchByDepositNameOrCategory;

  /// No description provided for @pleaseSelectWarehouseForStockAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Please select a warehouse before correcting stock.'**
  String get pleaseSelectWarehouseForStockAdjustment;

  /// No description provided for @enterQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity'**
  String get enterQuantity;

  /// No description provided for @noCategoryCreatedCreateFirst.
  ///
  /// In en, this message translates to:
  /// **'No categories yet. Add a category first.'**
  String get noCategoryCreatedCreateFirst;

  /// No description provided for @applyCoupon.
  ///
  /// In en, this message translates to:
  /// **'Apply Coupon'**
  String get applyCoupon;

  /// No description provided for @noCoupon.
  ///
  /// In en, this message translates to:
  /// **'No Coupon'**
  String get noCoupon;

  /// No description provided for @selectSaleUnpaidPartial.
  ///
  /// In en, this message translates to:
  /// **'Select a Sale (Unpaid or Partly Paid)'**
  String get selectSaleUnpaidPartial;

  /// No description provided for @pleaseSelectSaleToRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Please select a sale to record the payment.'**
  String get pleaseSelectSaleToRecordPayment;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get editProduct;

  /// No description provided for @restoreProduct.
  ///
  /// In en, this message translates to:
  /// **'Restore Product'**
  String get restoreProduct;

  /// No description provided for @productRestoredSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Product restored successfully.'**
  String get productRestoredSuccessfully;

  /// No description provided for @productNameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Product name is required.'**
  String get productNameIsRequired;

  /// No description provided for @categoryIsRequiredPleaseSelect.
  ///
  /// In en, this message translates to:
  /// **'Please select a category.'**
  String get categoryIsRequiredPleaseSelect;

  /// No description provided for @costPriceIsRequiredValid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid purchase price.'**
  String get costPriceIsRequiredValid;

  /// No description provided for @warehouseStock.
  ///
  /// In en, this message translates to:
  /// **'Stock in Warehouse'**
  String get warehouseStock;

  /// No description provided for @addAdjustmentItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item to Correct'**
  String get addAdjustmentItem;

  /// No description provided for @editAdjustmentItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Stock Correction'**
  String get editAdjustmentItem;

  /// No description provided for @addWeightWastageItem.
  ///
  /// In en, this message translates to:
  /// **'Add Wasted Item'**
  String get addWeightWastageItem;

  /// No description provided for @editWeightWastageItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Wasted Item'**
  String get editWeightWastageItem;

  /// No description provided for @addWeightLossItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item with Weight Loss'**
  String get addWeightLossItem;

  /// No description provided for @editWeightLossItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Weight Loss'**
  String get editWeightLossItem;

  /// No description provided for @addReturnItem.
  ///
  /// In en, this message translates to:
  /// **'Add Return Item'**
  String get addReturnItem;

  /// No description provided for @editReturnItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Return Item'**
  String get editReturnItem;

  /// No description provided for @enterBarcodeManually.
  ///
  /// In en, this message translates to:
  /// **'Enter barcode manually...'**
  String get enterBarcodeManually;

  /// No description provided for @searchPurchasePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search by reference, supplier, date or warehouse...'**
  String get searchPurchasePlaceholder;

  /// No description provided for @searchProductPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search by product name, code or barcode...'**
  String get searchProductPlaceholder;

  /// No description provided for @searchSalePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search by reference, customer, branch or date...'**
  String get searchSalePlaceholder;

  /// No description provided for @caughtUpActivities.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up!\nNew activity will appear here.'**
  String get caughtUpActivities;

  /// No description provided for @caughtUpNotifications.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up!\nNew notifications will appear here.'**
  String get caughtUpNotifications;

  /// No description provided for @recordWeightLoss.
  ///
  /// In en, this message translates to:
  /// **'Record Weight Loss'**
  String get recordWeightLoss;

  /// No description provided for @recordWeightWastage.
  ///
  /// In en, this message translates to:
  /// **'Record Wasted Stock'**
  String get recordWeightWastage;

  /// No description provided for @recordAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Correct Stock'**
  String get recordAdjustment;

  /// No description provided for @recordCollection.
  ///
  /// In en, this message translates to:
  /// **'Record Payment'**
  String get recordCollection;

  /// No description provided for @createSaleReturn.
  ///
  /// In en, this message translates to:
  /// **'Record Sales Return'**
  String get createSaleReturn;

  /// No description provided for @saveSettings.
  ///
  /// In en, this message translates to:
  /// **'Save Settings'**
  String get saveSettings;

  /// No description provided for @changingPasswordEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Changing Password...'**
  String get changingPasswordEllipsis;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @createUser.
  ///
  /// In en, this message translates to:
  /// **'Create User'**
  String get createUser;

  /// No description provided for @createExpense.
  ///
  /// In en, this message translates to:
  /// **'Create Expense'**
  String get createExpense;

  /// No description provided for @createPaymentType.
  ///
  /// In en, this message translates to:
  /// **'Create Payment Method'**
  String get createPaymentType;

  /// No description provided for @createOutlet.
  ///
  /// In en, this message translates to:
  /// **'Create Branch'**
  String get createOutlet;

  /// No description provided for @createCoupon.
  ///
  /// In en, this message translates to:
  /// **'Create Coupon'**
  String get createCoupon;

  /// No description provided for @createTaxRate.
  ///
  /// In en, this message translates to:
  /// **'Create Tax Rate'**
  String get createTaxRate;

  /// No description provided for @createDeposit.
  ///
  /// In en, this message translates to:
  /// **'Create Deposit'**
  String get createDeposit;

  /// No description provided for @createWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Create Warehouse'**
  String get createWarehouse;

  /// No description provided for @tapToSearchAndSelectPurchase.
  ///
  /// In en, this message translates to:
  /// **'Search for and select a purchase...'**
  String get tapToSearchAndSelectPurchase;

  /// No description provided for @tapToSearchAndSelectSale.
  ///
  /// In en, this message translates to:
  /// **'Search for and select a sale...'**
  String get tapToSearchAndSelectSale;

  /// No description provided for @tapToSearchAndSelectProduct.
  ///
  /// In en, this message translates to:
  /// **'Search for and select a product...'**
  String get tapToSearchAndSelectProduct;

  /// No description provided for @whatsAppSupportTooltip.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Support (01795584109)'**
  String get whatsAppSupportTooltip;

  /// No description provided for @whatsAppUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open WhatsApp. Please check if WhatsApp is installed.'**
  String get whatsAppUnavailable;

  /// No description provided for @bulkUploadProducts.
  ///
  /// In en, this message translates to:
  /// **'Bulk Upload Products'**
  String get bulkUploadProducts;

  /// No description provided for @downloadSampleExcel.
  ///
  /// In en, this message translates to:
  /// **'Download Sample Excel (.xlsx)'**
  String get downloadSampleExcel;

  /// No description provided for @downloadSampleCsv.
  ///
  /// In en, this message translates to:
  /// **'Download Sample CSV'**
  String get downloadSampleCsv;

  /// No description provided for @chooseFilePrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose an Excel (.xlsx/.xls) or CSV file'**
  String get chooseFilePrompt;

  /// No description provided for @importProducts.
  ///
  /// In en, this message translates to:
  /// **'Import Products'**
  String get importProducts;

  /// No description provided for @importingProducts.
  ///
  /// In en, this message translates to:
  /// **'Importing products, please wait...'**
  String get importingProducts;

  /// No description provided for @bulkImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Products imported successfully!'**
  String get bulkImportSuccess;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountInstructions.
  ///
  /// In en, this message translates to:
  /// **'To permanently delete your account and associated personal data, please contact your business administrator or email support at support@aloqbd.com.\n\nAccount deletion requests are processed within 48 hours.'**
  String get deleteAccountInstructions;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'ShopAide Training'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose one to get started'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingWatchVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch Training Video'**
  String get onboardingWatchVideo;

  /// No description provided for @onboardingWatchVideoSub.
  ///
  /// In en, this message translates to:
  /// **'Learn step by step'**
  String get onboardingWatchVideoSub;

  /// No description provided for @onboardingReadGuide.
  ///
  /// In en, this message translates to:
  /// **'Read User Guide'**
  String get onboardingReadGuide;

  /// No description provided for @onboardingReadGuideSub.
  ///
  /// In en, this message translates to:
  /// **'Simple one-page guide'**
  String get onboardingReadGuideSub;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Not now, remind me later'**
  String get onboardingSkip;

  /// No description provided for @onboardingVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Training Video'**
  String get onboardingVideoTitle;

  /// No description provided for @onboardingGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'User Guide'**
  String get onboardingGuideTitle;

  /// No description provided for @trainingCenter.
  ///
  /// In en, this message translates to:
  /// **'Training & Guide'**
  String get trainingCenter;

  /// No description provided for @trainingCenterSub.
  ///
  /// In en, this message translates to:
  /// **'Watch video or read the user guide'**
  String get trainingCenterSub;

  /// No description provided for @selectedWarehouses.
  ///
  /// In en, this message translates to:
  /// **'Selected Warehouses'**
  String get selectedWarehouses;

  /// No description provided for @tipSelectWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Tip: Select warehouses from the dropdown to assign to user'**
  String get tipSelectWarehouse;

  /// No description provided for @outletAssignment.
  ///
  /// In en, this message translates to:
  /// **'Outlet Assignment'**
  String get outletAssignment;

  /// No description provided for @selectedOutlets.
  ///
  /// In en, this message translates to:
  /// **'Selected Outlets'**
  String get selectedOutlets;

  /// No description provided for @tipSelectOutlet.
  ///
  /// In en, this message translates to:
  /// **'Tip: Select outlets from the dropdown to assign to user'**
  String get tipSelectOutlet;

  /// No description provided for @showingDeletedUsers.
  ///
  /// In en, this message translates to:
  /// **'Showing deleted users'**
  String get showingDeletedUsers;

  /// No description provided for @noUsersMatchSearch.
  ///
  /// In en, this message translates to:
  /// **'No users match your search'**
  String get noUsersMatchSearch;

  /// No description provided for @tryDifferentSearch.
  ///
  /// In en, this message translates to:
  /// **'Try a different name, email or phone'**
  String get tryDifferentSearch;

  /// No description provided for @noDeletedUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No Deleted Users Found'**
  String get noDeletedUsersFound;

  /// No description provided for @noDeletedUsersToShow.
  ///
  /// In en, this message translates to:
  /// **'There are no deleted users to show'**
  String get noDeletedUsersToShow;

  /// No description provided for @noPermissionForAction.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action. Contact your administrator.'**
  String get noPermissionForAction;

  /// No description provided for @sessionExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get sessionExpiredMessage;

  /// No description provided for @openInYouTube.
  ///
  /// In en, this message translates to:
  /// **'Watch in YouTube App'**
  String get openInYouTube;

  /// No description provided for @zoomToFill.
  ///
  /// In en, this message translates to:
  /// **'Zoom to Fill'**
  String get zoomToFill;

  /// No description provided for @zoomToFit.
  ///
  /// In en, this message translates to:
  /// **'Fit Screen'**
  String get zoomToFit;

  /// No description provided for @roleSystemBadge.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get roleSystemBadge;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @roleUpdatedOn.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String roleUpdatedOn(Object date);

  /// No description provided for @paywallBadge.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get paywallBadge;

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Professional version required'**
  String get paywallTitle;

  /// No description provided for @paywallPending.
  ///
  /// In en, this message translates to:
  /// **'Your payment verification request is under review. Premium features will be enabled after approval.'**
  String get paywallPending;

  /// No description provided for @paywallRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Your request has been rejected.'**
  String get paywallRequestRejected;

  /// No description provided for @paywallApplyAgainAfter.
  ///
  /// In en, this message translates to:
  /// **'You can apply again after {days} days.'**
  String paywallApplyAgainAfter(Object days);

  /// No description provided for @paywallPreviousRejected.
  ///
  /// In en, this message translates to:
  /// **'Your previous request was rejected. Make a new payment and apply.'**
  String get paywallPreviousRejected;

  /// No description provided for @paywallExpired.
  ///
  /// In en, this message translates to:
  /// **'Your Professional subscription has expired.'**
  String get paywallExpired;

  /// No description provided for @paywallRenew.
  ///
  /// In en, this message translates to:
  /// **'Make a new payment to renew.'**
  String get paywallRenew;

  /// No description provided for @paywallDefaultMessage.
  ///
  /// In en, this message translates to:
  /// **'This feature is only available on the Professional plan. Get unlimited access for just ৳{price} a month.'**
  String paywallDefaultMessage(Object price);

  /// No description provided for @paywallPlanName.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get paywallPlanName;

  /// No description provided for @paywallPricePerMonth.
  ///
  /// In en, this message translates to:
  /// **'৳{price}/month'**
  String paywallPricePerMonth(Object price);

  /// No description provided for @paywallApplyAfterDays.
  ///
  /// In en, this message translates to:
  /// **'Apply after {days} days'**
  String paywallApplyAfterDays(Object days);

  /// No description provided for @paywallUpgradeNow.
  ///
  /// In en, this message translates to:
  /// **'Upgrade Now'**
  String get paywallUpgradeNow;

  /// No description provided for @paywallNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get paywallNotNow;

  /// No description provided for @paywallFeatureReports.
  ///
  /// In en, this message translates to:
  /// **'All reports (sales, purchase, profit & loss, stock)'**
  String get paywallFeatureReports;

  /// No description provided for @paywallFeatureUsersRoles.
  ///
  /// In en, this message translates to:
  /// **'User and role management'**
  String get paywallFeatureUsersRoles;

  /// No description provided for @paywallFeatureMultiOutlet.
  ///
  /// In en, this message translates to:
  /// **'Multi-outlet management'**
  String get paywallFeatureMultiOutlet;

  /// No description provided for @paywallFeatureStockTransfer.
  ///
  /// In en, this message translates to:
  /// **'Stock transfer (between warehouses)'**
  String get paywallFeatureStockTransfer;

  /// No description provided for @paywallFeatureLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock notifications'**
  String get paywallFeatureLowStock;

  /// No description provided for @paywallFeatureAuditLog.
  ///
  /// In en, this message translates to:
  /// **'Audit log and activity history'**
  String get paywallFeatureAuditLog;

  /// No description provided for @paywallFeatureCoupons.
  ///
  /// In en, this message translates to:
  /// **'Coupon and discount management'**
  String get paywallFeatureCoupons;

  /// No description provided for @menuGroupSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get menuGroupSales;

  /// No description provided for @menuGroupPurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get menuGroupPurchase;

  /// No description provided for @menuGroupProduct.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get menuGroupProduct;

  /// No description provided for @menuGroupStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get menuGroupStock;

  /// No description provided for @menuGroupAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get menuGroupAccounts;

  /// No description provided for @menuGroupSetup.
  ///
  /// In en, this message translates to:
  /// **'Setup'**
  String get menuGroupSetup;

  /// No description provided for @lblCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get lblCode;

  /// No description provided for @lblCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get lblCreated;

  /// No description provided for @lblQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get lblQty;

  /// No description provided for @lblTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get lblTotal;

  /// No description provided for @lblStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get lblStock;

  /// No description provided for @lblFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get lblFrom;

  /// No description provided for @lblTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get lblTo;

  /// No description provided for @lblRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get lblRate;

  /// No description provided for @lblDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get lblDue;

  /// No description provided for @lblPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get lblPaid;

  /// No description provided for @lblPurchaseId.
  ///
  /// In en, this message translates to:
  /// **'Purchase Id'**
  String get lblPurchaseId;

  /// No description provided for @lblPurchasedQty.
  ///
  /// In en, this message translates to:
  /// **'Purchased Qty'**
  String get lblPurchasedQty;

  /// No description provided for @lblSaleItemId.
  ///
  /// In en, this message translates to:
  /// **'Sale Item ID'**
  String get lblSaleItemId;

  /// No description provided for @lblSaleRef.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get lblSaleRef;

  /// No description provided for @lblScanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan Barcode'**
  String get lblScanBarcode;

  /// No description provided for @autoCodeHint.
  ///
  /// In en, this message translates to:
  /// **'A unique code will be generated automatically from the name.'**
  String get autoCodeHint;

  /// No description provided for @searchingProducts.
  ///
  /// In en, this message translates to:
  /// **'Searching products...'**
  String get searchingProducts;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @selectSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get selectSearchHint;

  /// No description provided for @selectNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches found'**
  String get selectNoMatches;

  /// No description provided for @saleSavedOffline.
  ///
  /// In en, this message translates to:
  /// **'Sale saved offline'**
  String get saleSavedOffline;

  /// No description provided for @saleSavedOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'It will sync automatically when you\'re back online.'**
  String get saleSavedOfflineHint;

  /// No description provided for @saleOfflineSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The sale couldn\'t be saved on this phone. Please try again.'**
  String get saleOfflineSaveFailed;

  /// No description provided for @offlineBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get offlineBannerTitle;

  /// No description provided for @offlineBannerHint.
  ///
  /// In en, this message translates to:
  /// **'Sales you make will be saved on this phone and sent when you\'re back online.'**
  String get offlineBannerHint;

  /// No description provided for @offlineBannerSavedOne.
  ///
  /// In en, this message translates to:
  /// **'{count} sale saved on this phone. It will sync when you\'re back online.'**
  String offlineBannerSavedOne(Object count);

  /// No description provided for @offlineBannerSaved.
  ///
  /// In en, this message translates to:
  /// **'{count} sales saved on this phone. They\'ll sync when you\'re back online.'**
  String offlineBannerSaved(Object count);

  /// No description provided for @offlineSyncingOne.
  ///
  /// In en, this message translates to:
  /// **'Syncing {count} offline sale…'**
  String offlineSyncingOne(Object count);

  /// No description provided for @offlineSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing {count} offline sales…'**
  String offlineSyncing(Object count);

  /// No description provided for @offlineNeedAttentionOne.
  ///
  /// In en, this message translates to:
  /// **'{count} offline sale needs your attention'**
  String offlineNeedAttentionOne(Object count);

  /// No description provided for @offlineNeedAttention.
  ///
  /// In en, this message translates to:
  /// **'{count} offline sales need your attention'**
  String offlineNeedAttention(Object count);

  /// No description provided for @offlineWaitingOne.
  ///
  /// In en, this message translates to:
  /// **'{count} offline sale waiting to sync'**
  String offlineWaitingOne(Object count);

  /// No description provided for @offlineWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count} offline sales waiting to sync'**
  String offlineWaiting(Object count);

  /// No description provided for @offlineReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get offlineReview;

  /// No description provided for @offlineSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get offlineSyncNow;

  /// No description provided for @offlineSalesTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline sales'**
  String get offlineSalesTitle;

  /// No description provided for @offlineSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get offlineSummaryTitle;

  /// No description provided for @offlineSummaryOnlineHint.
  ///
  /// In en, this message translates to:
  /// **'Sales sync automatically while you\'re online.'**
  String get offlineSummaryOnlineHint;

  /// No description provided for @offlineStatusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get offlineStatusWaiting;

  /// No description provided for @offlineStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get offlineStatusFailed;

  /// No description provided for @offlineStatusReview.
  ///
  /// In en, this message translates to:
  /// **'Check needed'**
  String get offlineStatusReview;

  /// No description provided for @offlineReviewExplain.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm whether this sale reached the server. Check your sales list: if it\'s there, delete this copy; if not, send it.'**
  String get offlineReviewExplain;

  /// No description provided for @offlineFailedFallback.
  ///
  /// In en, this message translates to:
  /// **'The server didn\'t accept this sale.'**
  String get offlineFailedFallback;

  /// No description provided for @offlineSendAnyway.
  ///
  /// In en, this message translates to:
  /// **'Send anyway'**
  String get offlineSendAnyway;

  /// No description provided for @offlineDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this offline sale?'**
  String get offlineDeleteTitle;

  /// No description provided for @offlineDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It hasn\'t reached the server yet. Deleting it removes it permanently from this phone.'**
  String get offlineDeleteBody;

  /// No description provided for @offlineSaleDeleted.
  ///
  /// In en, this message translates to:
  /// **'Offline sale deleted'**
  String get offlineSaleDeleted;

  /// No description provided for @offlineEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'All offline sales are synced'**
  String get offlineEmptyTitle;

  /// No description provided for @offlineEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Sales made without internet appear here until they reach the server.'**
  String get offlineEmptyHint;

  /// No description provided for @offlineItemsOne.
  ///
  /// In en, this message translates to:
  /// **'{count} item'**
  String offlineItemsOne(Object count);

  /// No description provided for @offlineItems.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String offlineItems(Object count);

  /// No description provided for @offlineSalesSynced.
  ///
  /// In en, this message translates to:
  /// **'Offline sales synced'**
  String get offlineSalesSynced;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
