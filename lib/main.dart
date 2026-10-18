import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/ApiService/BrandApi/BrandApi.dart';
import 'package:deep_manage_app/ApiService/DepositApi/DepositApi.dart';
import 'package:deep_manage_app/ApiService/DepositCategoryApi/DepositCategoryApi.dart';
import 'package:deep_manage_app/ApiService/ExpenseApi/ExpenseApi.dart';
import 'package:deep_manage_app/ApiService/ExpenseCategoryApi/ExpenseCategoryApi.dart';
import 'package:deep_manage_app/ApiService/OutletApi/OutletApi.dart';
import 'package:deep_manage_app/ApiService/PaymentTypeApi/PaymentTypeApi.dart';
import 'package:deep_manage_app/ApiService/ProductCategoryApi/ProductCategoryApi.dart';
import 'package:deep_manage_app/ApiService/ProfitLossReportApi/ProfitLossReportApi.dart';
import 'package:deep_manage_app/ApiService/PurchaseApi/PurchaseApi.dart';
import 'package:deep_manage_app/ApiService/PurchaseReportApi/PurchaseReportApi.dart';
import 'package:deep_manage_app/ApiService/StockReportApi/StockReportApi.dart';
import 'package:deep_manage_app/ApiService/UserApi/UserApi.dart';
import 'package:deep_manage_app/ApiService/WarehouseApi/WarehouseApi.dart';
import 'package:deep_manage_app/ApiService/StockAdjustmentApi/StockAdjustmentApi.dart';
import 'package:deep_manage_app/ApiService/DashboardApi/DashboardApi.dart';
import 'package:deep_manage_app/ApiService/NotificationApi/NotificationApi.dart';
import 'package:deep_manage_app/ApiService/TaxRateApi/TaxRateApi.dart';
import 'package:deep_manage_app/ApiService/CouponApi/CouponApi.dart';
import 'package:deep_manage_app/ApiService/PaymentCollectionApi/PaymentCollectionApi.dart';
import 'package:deep_manage_app/ApiService/ShopSettingsApi/ShopSettingsApi.dart';
import 'package:deep_manage_app/ApiService/WeightLessApi/WeightLessApi.dart';
import 'package:deep_manage_app/ApiService/SubscriptionApi/SubscriptionApi.dart';
import 'package:deep_manage_app/Bloc/Brand/BrandBloc.dart';
import 'package:deep_manage_app/Bloc/Deposit/DepositBloc.dart';
import 'package:deep_manage_app/Bloc/DepositCategory/DepositCategoryBloc.dart';
import 'package:deep_manage_app/Bloc/Expense/ExpenseBloc.dart';
import 'package:deep_manage_app/Bloc/ExpenseCategory/ExpenseCategoryBloc.dart';
import 'package:deep_manage_app/Bloc/Navigation/NavigationBloc.dart';
import 'package:deep_manage_app/Bloc/Outlet/OutletBloc.dart';
import 'package:deep_manage_app/Bloc/PaymentType/PaymentTypeBloc.dart';
import 'package:deep_manage_app/Bloc/Product/ProductBloc.dart';
import 'package:deep_manage_app/Bloc/ProductCategory/ProductCategoryBloc.dart';
import 'package:deep_manage_app/Bloc/ProfitLossReport/ProfitLossReportBloc.dart';
import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportBloc.dart';
import 'package:deep_manage_app/Bloc/SaleReport/SaleReportBloc.dart';
import 'package:deep_manage_app/Bloc/StockReport/StockReportBloc.dart';
import 'package:deep_manage_app/Bloc/SupplierReport/SupplierReportBloc.dart';
import 'package:deep_manage_app/Bloc/CustomerReport/CustomerReportBloc.dart';
import 'package:deep_manage_app/Bloc/ExpenseReport/ExpenseReportBloc.dart';
import 'package:deep_manage_app/Bloc/Role/RoleBloc.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseBloc.dart';
import 'package:deep_manage_app/Bloc/WeightLess/WeightLessBloc.dart';
import 'package:deep_manage_app/Bloc/StockAdjustment/StockAdjustmentBloc.dart';
import 'package:deep_manage_app/Bloc/Dashboard/DashboardBloc.dart';
import 'package:deep_manage_app/Bloc/Notification/NotificationBloc.dart';
import 'package:deep_manage_app/Bloc/TaxRate/TaxRateBloc.dart';
import 'package:deep_manage_app/Bloc/Coupon/CouponBloc.dart';
import 'package:deep_manage_app/Bloc/PaymentCollection/PaymentCollectionBloc.dart';
import 'package:deep_manage_app/Bloc/ShopSettings/ShopSettingsBloc.dart';
import 'package:deep_manage_app/Bloc/WeightWastage/WeightWastageBloc.dart';
import 'package:deep_manage_app/Bloc/Subscription/SubscriptionCubit.dart';
import 'package:deep_manage_app/Repository/BrandRepository.dart';
import 'package:deep_manage_app/Repository/DepositCategoryRespository.dart';
import 'package:deep_manage_app/Repository/DepositRepository.dart';
import 'package:deep_manage_app/Repository/ExpenseCategoryRepository.dart';
import 'package:deep_manage_app/Repository/ExpenseRepository.dart';
import 'package:deep_manage_app/Repository/OutletRepository.dart';
import 'package:deep_manage_app/Repository/PaymentTypeRepository.dart';
import 'package:deep_manage_app/Repository/ProductCategoryRepository.dart';
import 'package:deep_manage_app/Repository/ProductRepository.dart';
import 'package:deep_manage_app/Repository/PurchaseReportRepository.dart';
import 'package:deep_manage_app/Repository/PurchaseRepository.dart';
import 'package:deep_manage_app/Repository/SaleReportRepository.dart';
import 'package:deep_manage_app/Repository/SupplierReportRepository.dart';
import 'package:deep_manage_app/Repository/CustomerReportRepository.dart';
import 'package:deep_manage_app/Repository/PartyOptionRepository.dart';
import 'package:deep_manage_app/Repository/ExpenseReportRepository.dart';
import 'package:deep_manage_app/Repository/SaleRepository.dart';
import 'package:deep_manage_app/Repository/UserRepository.dart';
import 'package:deep_manage_app/Repository/WarehouseRepository.dart';
import 'package:deep_manage_app/Repository/WeightLessRepository.dart';
import 'package:deep_manage_app/Repository/StockAdjustmentRepository.dart';
import 'package:deep_manage_app/Repository/DashboardRepository.dart';
import 'package:deep_manage_app/Repository/NotificationRepository.dart';
import 'package:deep_manage_app/Repository/TaxRateRepository.dart';
import 'package:deep_manage_app/Repository/CouponRepository.dart';
import 'package:deep_manage_app/Repository/PaymentCollectionRepository.dart';
import 'package:deep_manage_app/Repository/ShopSettingsRepository.dart';
import 'package:deep_manage_app/Repository/WeightWastageRepository.dart';
import 'package:deep_manage_app/ApiService/StockTransferApi/StockTransferApi.dart';
import 'package:deep_manage_app/Repository/StockTransferRepository.dart';
import 'package:deep_manage_app/Bloc/StockTransfer/StockTransferBloc.dart';
import 'package:deep_manage_app/ApiService/StockLedgerApi/StockLedgerApi.dart';
import 'package:deep_manage_app/Repository/StockLedgerRepository.dart';
import 'package:deep_manage_app/Bloc/StockLedger/StockLedgerBloc.dart';
import 'package:deep_manage_app/ApiService/PurchaseReturnApi/PurchaseReturnApi.dart';
import 'package:deep_manage_app/Repository/PurchaseReturnRepository.dart';
import 'package:deep_manage_app/Bloc/PurchaseReturn/PurchaseReturnBloc.dart';
import 'package:deep_manage_app/ApiService/AuditLogApi/AuditLogApi.dart';
import 'package:deep_manage_app/Repository/AuditLogRepository.dart';
import 'package:deep_manage_app/Bloc/AuditLog/AuditLogBloc.dart';
import 'package:deep_manage_app/Service/AppSetup.dart';
import 'package:deep_manage_app/Styles/AppTheme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../Bloc/Authentication/AuthBloc.dart';
import '../View/Authentication/LoginScreen.dart';
import '../Repository/AuthRepository.dart';
import 'ApiService/ProductApi/ProductApi.dart';
import 'ApiService/RoleApi/RoleApi.dart';
import 'ApiService/SaleApi/SaleApi.dart';
import 'ApiService/SaleReportApi/SaleReportApi.dart';
import 'ApiService/SaleReturnApi/SaleReturnApi.dart';
import 'ApiService/SupplierReport/SupplierReportApi.dart';
import 'ApiService/CustomerReport/CustomerReportApi.dart';
import 'ApiService/PartyOption/PartyOptionApi.dart';
import 'ApiService/ExpenseReport/ExpenseReportApi.dart';
import 'ApiService/WeightWastageApi/WeightWastageApi.dart';
import 'Bloc/Authentication/AuthEvent.dart';
import 'Bloc/HomeScreen/HomeScreenBloc.dart';
import 'Bloc/ProductOverview/ProductOverviewBloc.dart';
import 'Bloc/Purchase/PurchaseBloc.dart';
import 'Bloc/Sale/SaleBloc.dart';
import 'Bloc/SaleReturn/SaleReturnBloc.dart';
import 'Bloc/User/UserBloc.dart';
import 'Component/NavigationBar/CustomBottomNavigationBar.dart';
import 'Repository/ProfitLossReportRepository.dart';
import 'Repository/RoleRepository.dart';
import 'Repository/SaleReturnRepository.dart';
import 'Repository/StockReportRepository.dart';
import 'Service/AuthGate.dart';
import 'Service/GlobalBloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'Bloc/Language/LanguageCubit.dart';
import 'Service/LocalNotificationService.dart';
import 'Service/ConnectivityService.dart';
import 'Service/OfflineSyncService.dart';
import 'Service/SessionRefresher.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Clear any stale in-flight refresh future that Android's warm-restart may
  // have left behind from a prior session. Without this, the auth check on
  // reopening the app can await a future that will never complete, leaving the
  // splash screen frozen indefinitely.
  SessionRefresher.resetOnStartup();

  await LocalNotificationService.initialize();
  // Schedule daily summary at 11pm Bangladesh time if user has it enabled
  await LocalNotificationService.scheduleDailySummary();
  ConnectivityService.initialize();
  
  // Setup global error handling for production safety
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    if (kDebugMode) {
      debugPrint('Caught Flutter Error: ${details.exception}');
    }
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) {
      debugPrint('Caught Unhandled Platform Error: $error');
    }
    return true;
  };

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    final dio = AppSetup.createDio();

    final roleApi = RoleApi(dio);
    final userApi = UserApi(dio);
    final warehouseApi = WarehouseApi(dio);
    final outletApi = OutletApi(dio);
    final expenseCategoryApi  = ExpenseCategoryApi(dio);
    final expenseApi = ExpenseApi(dio);
    final depositCategoryApi = DepositCategoryApi(dio);
    final depositApi = DepositApi(dio);
    final brandApi = BrandApi(dio);
    final productCategoryApi = ProductCategoryApi(dio);
    final productApi = ProductApi(dio);
    final paymentTypeApi = PaymentTypeApi(dio);
    final purchaseApi = PurchaseApi(dio);
    final saleApi = SaleApi(dio);
    OfflineSyncService.initialize(saleApi);
    final saleReturnApi = SaleReturnApi(dio);
    final weightLessApi = WeightLessApi(dio);
    final weightWastageApi = WeightWastageApi(dio);
    final purchaseReportApi = PurchaseReportApi(dio);
    final saleReportApi = SaleReportApi(dio);
    final supplierReportApi = SupplierReportApi(dio);
    final customerReportApi = CustomerReportApi(dio);
    final partyOptionApi = PartyOptionApi(dio);
    final expenseReportApi = ExpenseReportApi(dio);
    final profitLossReportApi = ProfitLossReportApi(dio);
    final stockReportApi = StockReportApi(dio);
    final stockAdjustmentApi = StockAdjustmentApi(dio);
    final dashboardApi = DashboardApi(dio);
    final notificationApi = NotificationApi(dio);
    final taxRateApi = TaxRateApi(dio);
    final couponApi = CouponApi(dio);
    final paymentCollectionApi = PaymentCollectionApi(dio);
    final shopSettingsApi = ShopSettingsApi(dio);
    final stockTransferApi = StockTransferApi(dio);
    final stockLedgerApi = StockLedgerApi(dio);
    final purchaseReturnApi = PurchaseReturnApi(dio);
    final auditLogApi = AuditLogApi(dio);
    final subscriptionApi = SubscriptionApi(dio);

    final authRepository = AuthRepository(dio);
    final roleRepository = RoleRepository(roleApi);
    final userRepository = UserRepository(userApi: userApi);
    final warehouseRepository = WarehouseRepository(warehouseApi: warehouseApi);
    final outletRepository = OutletRepository(outletApi: outletApi);
    final expenseCategoryRepository = ExpenseCategoryRepository(expenseCategoryApi: expenseCategoryApi);
    final expenseRepository = ExpenseRepository(expenseApi: expenseApi);
    final depositCategoryRepository = DepositCategoryRepository(depositCategoryApi: depositCategoryApi);
    final depositRepository = DepositRepository(depositApi: depositApi);
    final brandRepository = BrandRepository(brandApi: brandApi);
    final productCategoryRepository = ProductCategoryRepository(productCategoryApi: productCategoryApi);
    final productRepository = ProductRepository(productApi: productApi);
    final paymentTypeRepository = PaymentTypeRepository(paymentTypeApi: paymentTypeApi);
    final purchaseRepository = PurchaseRepository(purchaseApi: purchaseApi);
    final saleRepository = SaleRepository(saleApi: saleApi);
    final saleReturnRepository = SaleReturnRepository(saleReturnApi: saleReturnApi);
    final weightLessRepository = WeightLessRepository(weightLessApi: weightLessApi);
    final weightWastageRepository = WeightWastageRepository(weightWastageApi: weightWastageApi);
    final purchaseReportRepository = PurchaseReportRepository(purchaseReportApi: purchaseReportApi);
    final saleReportRepository = SaleReportRepository(saleReportApi: saleReportApi);
    final supplierReportRepository = SupplierReportRepository(supplierReportApi: supplierReportApi);
    final customerReportRepository = CustomerReportRepository(customerReportApi: customerReportApi);
    final partyOptionRepository = PartyOptionRepository(partyOptionApi: partyOptionApi);
    final expenseReportRepository = ExpenseReportRepository(expenseReportApi: expenseReportApi);
    final profitLossReportRepository = ProfitLossReportRepository(profitLossReportApi: profitLossReportApi);
    final stockReportRepository = StockReportRepository(stockReportApi: stockReportApi);
    final stockAdjustmentRepository = StockAdjustmentRepository(stockAdjustmentApi: stockAdjustmentApi);
    final dashboardRepository = DashboardRepository(dashboardApi: dashboardApi);
    final notificationRepository = NotificationRepository(notificationApi: notificationApi);
    final taxRateRepository = TaxRateRepository(taxRateApi: taxRateApi);
    final couponRepository = CouponRepository(couponApi: couponApi);
    final paymentCollectionRepository = PaymentCollectionRepository(paymentCollectionApi: paymentCollectionApi);
    final shopSettingsRepository = ShopSettingsRepository(shopSettingsApi: shopSettingsApi);
    final stockTransferRepository = StockTransferRepository(stockTransferApi);
    final stockLedgerRepository = StockLedgerRepository(stockLedgerApi);
    final purchaseReturnRepository = PurchaseReturnRepository(purchaseReturnApi: purchaseReturnApi);
    final auditLogRepository = AuditLogRepository(auditLogApi: auditLogApi);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ProductRepository>.value(value: productRepository),
        RepositoryProvider<WarehouseRepository>.value(value: warehouseRepository),
        RepositoryProvider<OutletRepository>.value(value: outletRepository),
        RepositoryProvider<PartyOptionRepository>.value(value: partyOptionRepository),
      ],
      child: MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context){
              final bloc = AuthBloc(authRepository: authRepository)
                ..add(CheckLoginStatusEvent());

              GlobalBloc.authBloc = bloc;
              return bloc;
          }
        ),
        BlocProvider(
          create: (context) => NavigationBloc(),
        ),
        BlocProvider(
          create: (context) => PurchaseReportBloc(purchaseReportRepository: purchaseReportRepository),
        ),
        BlocProvider(
          create: (context) => SaleReportBloc(saleReportRepository: saleReportRepository),
        ),
        BlocProvider(
          create: (context) => SupplierReportBloc(supplierReportRepository: supplierReportRepository),
        ),
        BlocProvider(
          create: (context) => CustomerReportBloc(customerReportRepository: customerReportRepository),
        ),
        BlocProvider(
          create: (context) => ExpenseReportBloc(expenseReportRepository: expenseReportRepository),
        ),
        BlocProvider(
          create: (context) => RoleBloc(roleRepository: roleRepository),
        ),
        BlocProvider(
          create: (context) => UserBloc(userRepository: userRepository),
        ),
        BlocProvider(
          create: (context) => WarehouseBloc(warehouseRepository: warehouseRepository),
        ),
        BlocProvider(
          create: (context) => OutletBloc(outletRepository: outletRepository),
        ),
        BlocProvider(
          create: (context) => ExpenseCategoryBloc(expenseCategoryRepository: expenseCategoryRepository),
        ),
        BlocProvider(
          create: (context) => ExpenseBloc(expenseRepository: expenseRepository),
        ),
        BlocProvider(
          create: (context) => DepositCategoryBloc(depositCategoryRepository: depositCategoryRepository),
        ),
        BlocProvider(
          create: (context) => DepositBloc(depositRepository: depositRepository),
        ),
        BlocProvider(
          create: (context) => BrandBloc(brandRepository: brandRepository),
        ),
        BlocProvider(
          create: (context) => ProductCategoryBloc(productCategoryRepository: productCategoryRepository),
        ),
        BlocProvider(
          create: (context) => ProductBloc(productRepository: productRepository),
        ),
        BlocProvider(
          create: (context) => PaymentTypeBloc(paymentTypeRepository: paymentTypeRepository),
        ),
        BlocProvider(
          create: (context) => PurchaseBloc(purchaseRepository: purchaseRepository),
        ),
        BlocProvider(
          create: (context) => SaleBloc(
            saleRepository: saleRepository,
            productRepository: productRepository,
          ),
        ),
        BlocProvider(
          create: (context) => SaleReturnBloc(saleReturnRepository: saleReturnRepository),
        ),
        BlocProvider(
          create: (context) => WeightLessBloc(weightLessRepository: weightLessRepository),
        ),
        BlocProvider(
          create: (context) => WeightWastageBloc(weightWastageRepository: weightWastageRepository),
        ),
        BlocProvider(
          create: (context) => ProfitLossReportBloc(profitLossReportRepository: profitLossReportRepository,),
        ),
        BlocProvider(
          create: (context) => StockReportBloc(stockReportRepository: stockReportRepository,),
        ),
        BlocProvider(
          create: (context) => ProductOverviewBloc(stockReportRepository: stockReportRepository,),
        ),
        BlocProvider(
            create: (context) => HomeScreenBloc(dashboardRepository: dashboardRepository)
        ),
        BlocProvider(
            create: (context) => StockAdjustmentBloc(stockAdjustmentRepository: stockAdjustmentRepository)
        ),
        BlocProvider(
            create: (context) => DashboardBloc(dashboardRepository: dashboardRepository)
        ),
        BlocProvider(
            create: (context) => NotificationBloc(notificationRepository: notificationRepository)
        ),
        BlocProvider(
            create: (context) => TaxRateBloc(taxRateRepository: taxRateRepository)
        ),
        BlocProvider(
            create: (context) => CouponBloc(couponRepository: couponRepository)
        ),
        BlocProvider(
            create: (context) => PaymentCollectionBloc(paymentCollectionRepository: paymentCollectionRepository)
        ),
        BlocProvider(
            create: (context) => ShopSettingsBloc(shopSettingsRepository: shopSettingsRepository)
        ),
        BlocProvider(
            create: (context) => StockTransferBloc(stockTransferRepository)
        ),
        BlocProvider(
            create: (context) => StockLedgerBloc(stockLedgerRepository)
        ),
        BlocProvider(
            create: (context) => PurchaseReturnBloc(purchaseReturnRepository: purchaseReturnRepository)
        ),
        BlocProvider(
            create: (context) => AuditLogBloc(auditLogRepository: auditLogRepository)
        ),
        BlocProvider(
            create: (context) => LanguageCubit()
        ),
        BlocProvider(
            create: (context) => SubscriptionCubit(subscriptionApi)
        ),

      ],
        child: BlocBuilder<LanguageCubit, Locale>(
          builder: (context, locale) => MaterialApp(
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (context) =>
                AppLocalizations.of(context).inventoryManagement,
            theme: buildAppTheme(),
            locale: locale,
            supportedLocales: const [Locale('bn'), Locale('en')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: AuthGate(),

            routes: {
              '/home': (context) => const CustomBottomNavigationBar(),
              '/login': (context) => LoginScreen(),
            },
          ),
        ),
      ),
    );
  }
}