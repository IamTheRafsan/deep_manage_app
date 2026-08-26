import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:deep_manage_app/Bloc/Authentication/AuthBloc.dart';
import 'package:deep_manage_app/Bloc/Authentication/AuthEvent.dart';
import 'package:deep_manage_app/Bloc/Authentication/AuthState.dart';
import 'package:deep_manage_app/Bloc/HomeScreen/HomeScreenBloc.dart';
import 'package:deep_manage_app/Bloc/HomeScreen/HomeScreenEvent.dart';
import 'package:deep_manage_app/Bloc/HomeScreen/HomeScreenState.dart';
import 'package:deep_manage_app/Bloc/Language/LanguageCubit.dart';
import 'package:deep_manage_app/Bloc/Navigation/NavigationBloc.dart';
import 'package:deep_manage_app/Bloc/ProductOverview/ProductOverviewBloc.dart';
import 'package:deep_manage_app/Bloc/ProductOverview/ProductOverviewEvent.dart';
import 'package:deep_manage_app/Bloc/ProductOverview/ProductOverviewState.dart';
import 'package:deep_manage_app/Model/StockReport/ProductStockModel.dart';
import 'package:deep_manage_app/Model/User/UserModel.dart';
import 'package:deep_manage_app/View/HomeScreen/HomeScreen.dart';
import 'package:deep_manage_app/View/ProductOverview/ProductOverviewScreen.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';

class _FakeHomeBloc extends Bloc<HomeScreenEvent, HomeScreenState>
    implements HomeScreenBloc {
  _FakeHomeBloc(super.initial) {
    on<LoadHomeDashboard>((_, __) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeOverviewBloc
    extends Bloc<ProductOverviewEvent, ProductOverviewState>
    implements ProductOverviewBloc {
  _FakeOverviewBloc(super.initial) {
    on<LoadOverviewProducts>((_, __) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthBloc extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  _FakeAuthBloc(super.initial);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

HomeDashboardData _dashboardData() => HomeDashboardData(
      totalRevenue: 1284500.75,
      totalExpenses: 987654.25,
      netProfit: 296846.50,
      todayProfit: -45678.90,
      monthlySales: 12845000.00,
      monthlyProfit: 2968460.50,
      salesDue: 456789.00,
      purchaseDue: 987654.00,
      todayDeposits: 1000.00,
      salesCount: 1234,
      expensesCount: 56,
      inStockCount: 4200,
      lowStockCount: 12,
      outOfStockCount: 3,
      totalProducts: 4215,
      revenueTrend: const [120000, 145000, 98000, 210000, 180000, 260000, 271500],
      expenseTrend: const [45000, 32000, 89000, 12000, 54000, 67000, 98765],
      recentSales: const [],
      recentPurchases: const [],
      topProducts: const [],
    );

ProductStockModel _product({
  required String name,
  required String code,
  required double stock,
  required double minLevel,
  required double value,
}) =>
    ProductStockModel(
      productId: 1,
      productName: name,
      productCode: code,
      price: 100,
      costPrice: 0,
      minimumStockLevel: minLevel,
      openingStock: 0,
      currentStock: stock,
      stockValue: value,
      stockCostValue: 0,
      totalPurchased: 0,
      totalSold: 0,
      totalReturned: 0,
      stockTransferredIn: 0,
      stockTransferredOut: 0,
      positiveAdjustment: 0,
      negativeAdjustment: 0,
      totalWeightLess: 0,
      totalWeightWastage: 0,
      stockStatusString: 'IN_STOCK',
    );

UserModel _dummyUser() => UserModel(
      userId: 'usr-1',
      firstName: 'Admin',
      lastName: 'User',
      email: 'admin@example.com',
      gender: 'MALE',
      mobile: '01700000000',
      country: 'Bangladesh',
      city: 'Dhaka',
      address: 'Dhaka',
      roles: const ['OWNER'],
      permissions: const [
        'VIEW_SALE', 'CREATE_SALE', 'VIEW_PRODUCT', 'CREATE_PRODUCT',
        'VIEW_SALE_REPORT', 'VIEW_PURCHASE_REPORT', 'VIEW_STOCK_REPORT'
      ],
      warehouses: const [],
      outlets: const [],
      deleted: false,
    );

Widget _wrap(Widget child, {required List<BlocProvider> providers}) {
  return MultiBlocProvider(
    providers: [
      ...providers,
      BlocProvider<NavigationBloc>(create: (_) => NavigationBloc()),
      BlocProvider<LanguageCubit>(create: (_) => LanguageCubit()),
      BlocProvider<AuthBloc>(
        create: (_) => _FakeAuthBloc(
          AuthSuccess(token: 'dummy', user: _dummyUser()),
        ),
      ),
    ],
    child: MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('bn')],
      home: child,
    ),
  );
}

void _setSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size * tester.view.devicePixelRatio;
  addTearDown(tester.view.resetPhysicalSize);
}

void main() {
  const sizes = {
    'small phone 320x568': Size(320, 568),
    'standard phone 390x844': Size(390, 844),
    'landscape phone 800x360': Size(800, 360),
    'tablet 768x1024': Size(768, 1024),
  };

  group('HomeScreen layout', () {
    for (final entry in sizes.entries) {
      testWidgets('renders without overflow at ${entry.key}', (tester) async {
        _setSize(tester, entry.value);

        await tester.pumpWidget(
          _wrap(
            const HomeScreen(),
            providers: [
              BlocProvider<HomeScreenBloc>(
                create: (_) => _FakeHomeBloc(HomeLoaded(_dashboardData())),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('renders without overflow at large font scale', (tester) async {
      _setSize(tester, const Size(320, 568));

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: _wrap(
            const HomeScreen(),
            providers: [
              BlocProvider<HomeScreenBloc>(
                create: (_) => _FakeHomeBloc(HomeLoaded(_dashboardData())),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('renders empty dashboard without overflow', (tester) async {
      _setSize(tester, const Size(320, 568));

      final empty = HomeDashboardData(
        totalRevenue: 0,
        totalExpenses: 0,
        netProfit: 0,
        todayProfit: 0,
        monthlySales: 0,
        monthlyProfit: 0,
        salesDue: 0,
        purchaseDue: 0,
        todayDeposits: 0,
        salesCount: 0,
        expensesCount: 0,
        inStockCount: 0,
        lowStockCount: 0,
        outOfStockCount: 0,
        totalProducts: 0,
        revenueTrend: const [],
        expenseTrend: const [],
        recentSales: const [],
        recentPurchases: const [],
        topProducts: const [],
      );

      await tester.pumpWidget(
        _wrap(
          const HomeScreen(),
          providers: [
            BlocProvider<HomeScreenBloc>(
              create: (_) => _FakeHomeBloc(HomeLoaded(empty)),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('renders error state cleanly without crashing', (tester) async {
      _setSize(tester, const Size(320, 568));

      await tester.pumpWidget(
        _wrap(
          const HomeScreen(),
          providers: [
            BlocProvider<HomeScreenBloc>(
              create: (_) => _FakeHomeBloc(
                const HomeError(
                  'Connection failed: the server took too long to respond. '
                  'Check your network settings and try again in a moment.',
                ),
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('ProductOverviewScreen layout', () {
    final products = [
      _product(
        name: 'Premium Long Grain Basmati Rice Export Quality 50kg Jute Sack',
        code: 'PRD-2024-RICE-BASMATI-PREMIUM-001',
        stock: 1284.5,
        minLevel: 100,
        value: 1284500.75,
      ),
      _product(
        name: 'Salt',
        code: 'S1',
        stock: 0,
        minLevel: 50,
        value: 0,
      ),
      _product(
        name: 'Sugar',
        code: 'SUG-002',
        stock: 12,
        minLevel: 100,
        value: 4500.25,
      ),
    ];

    for (final entry in sizes.entries) {
      testWidgets('renders without overflow at ${entry.key}', (tester) async {
        _setSize(tester, entry.value);

        await tester.pumpWidget(
          _wrap(
            const ProductOverviewScreen(),
            providers: [
              BlocProvider<ProductOverviewBloc>(
                create: (_) => _FakeOverviewBloc(
                  OverviewLoaded(products: products, totalProducts: 3),
                ),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('renders without overflow at large font scale', (tester) async {
      _setSize(tester, const Size(320, 568));

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: _wrap(
            const ProductOverviewScreen(),
            providers: [
              BlocProvider<ProductOverviewBloc>(
                create: (_) => _FakeOverviewBloc(
                  OverviewLoaded(products: products, totalProducts: 3),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('renders empty state without overflow', (tester) async {
      _setSize(tester, const Size(320, 568));

      await tester.pumpWidget(
        _wrap(
          const ProductOverviewScreen(),
          providers: [
            BlocProvider<ProductOverviewBloc>(
              create: (_) => _FakeOverviewBloc(
                const OverviewLoaded(products: [], totalProducts: 0),
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
