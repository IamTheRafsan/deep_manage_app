import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:deep_manage_app/Bloc/HomeScreen/HomeScreenBloc.dart';
import 'package:deep_manage_app/Bloc/HomeScreen/HomeScreenEvent.dart';
import 'package:deep_manage_app/Bloc/HomeScreen/HomeScreenState.dart';
import 'package:deep_manage_app/Bloc/Navigation/NavigationBloc.dart';
import 'package:deep_manage_app/Bloc/ProductOverview/ProductOverviewBloc.dart';
import 'package:deep_manage_app/Bloc/ProductOverview/ProductOverviewEvent.dart';
import 'package:deep_manage_app/Bloc/ProductOverview/ProductOverviewState.dart';
import 'package:deep_manage_app/Model/StockReport/ProductStockModel.dart';
import 'package:deep_manage_app/View/HomeScreen/HomeScreen.dart';
import 'package:deep_manage_app/View/ProductOverview/ProductOverviewScreen.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';

/// Layout regression tests for the two dashboard tabs.
///
/// These exist because both screens overflowed on small phones. Flutter
/// reports an overflow through FlutterError, which `tester.takeException()`
/// surfaces — so a plain pump at a narrow size is a real assertion, not a
/// smoke test. Each screen is exercised at the narrowest phone width we
/// support (320dp) and with the font scale turned up.

/// Stands in for the real bloc so no HTTP or repository is involved.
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

/// Deliberately hostile data: 7-figure money, a product name far longer than
/// any card, and a full set of trend points.
HomeDashboardData _dashboardData() => HomeDashboardData(
      totalRevenue: 1284500.75,
      totalExpenses: 987654.25,
      netProfit: 296846.50,
      todayProfit: -45678.90,
      monthlySales: 12845000.00,
      monthlyProfit: 2968460.50,
      salesDue: 456789.00,
      purchaseDue: 987654.00,
      salesCount: 1234,
      expensesCount: 56,
      inStockCount: 145,
      lowStockCount: 23,
      outOfStockCount: 7,
      totalProducts: 175,
      revenueTrend: const [12000, 45000, 23000, 78000, 34000, 91000, 56000],
      expenseTrend: const [8000, 32000, 19000, 51000, 27000, 63000, 41000],
      recentSales: [
        _FakeSale('Muhammad Abdur Rahman Chowdhury Trading Company', 1284500.75),
        _FakeSale('Karim', 250.00),
      ],
      recentPurchases: [
        _FakePurchase('International Wholesale Supplies Limited', 987654.25),
      ],
      topProducts: [
        _FakeProduct('Premium Basmati Rice 50kg Export Quality Sack', 4521.5),
        _FakeProduct('Salt', 12),
      ],
    );

class _FakeSale {
  final String customerName;
  final double totalAmount;
  _FakeSale(this.customerName, this.totalAmount);
}

class _FakePurchase {
  final String supplierName;
  final double totalAmount;
  _FakePurchase(this.supplierName, this.totalAmount);
}

class _FakeProduct {
  final String productName;
  final double quantitySold;
  _FakeProduct(this.productName, this.quantitySold);
}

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
      minimumStockLevel: minLevel,
      openingStock: 0,
      currentStock: stock,
      stockValue: value,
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

Widget _wrap(Widget child, {required List<BlocProvider> providers}) {
  return MultiBlocProvider(
    providers: [
      ...providers,
      BlocProvider<NavigationBloc>(create: (_) => NavigationBloc()),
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

/// Sets a screen size given in logical pixels.
void _setSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size * tester.view.devicePixelRatio;
  addTearDown(tester.view.resetPhysicalSize);
}

void main() {
  // Phone sizes that actually ship. 320x568 is the narrowest Android/iOS
  // target still in use and is where the old layout broke.
  const sizes = <String, Size>{
    'small phone 320x568': Size(320, 568),
    'common phone 360x800': Size(360, 800),
    'large phone 412x915': Size(412, 915),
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
          // Above the screen's own 1.3 clamp, to prove the clamp holds.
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

      // A brand-new shop: every figure zero, every list empty. This used to
      // hand fl_chart a maxY of 0.
      final empty = HomeDashboardData(
        totalRevenue: 0,
        totalExpenses: 0,
        netProfit: 0,
        todayProfit: 0,
        monthlySales: 0,
        monthlyProfit: 0,
        salesDue: 0,
        purchaseDue: 0,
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

    testWidgets('renders error state without overflow', (tester) async {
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
