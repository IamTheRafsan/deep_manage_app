import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Repository/DashboardRepository.dart';
import 'HomeScreenEvent.dart';
import 'HomeScreenState.dart';


class HomeScreenBloc extends Bloc<HomeScreenEvent, HomeScreenState> {
  final DashboardRepository dashboardRepository;

  HomeScreenBloc({required this.dashboardRepository}) : super(const HomeInitial()) {
    on<LoadHomeDashboard>(_loadDashboard);
  }

  Future<void> _loadDashboard(
      LoadHomeDashboard event,
      Emitter<HomeScreenState> emit,
      ) async {
    emit(const HomeLoading());

    try {
      final summary = await dashboardRepository.getDashboardSummary();

      final int inStock = (summary.totalProducts -
              summary.lowStockCount -
              summary.outOfStockCount)
          .clamp(0, summary.totalProducts);

      final data = HomeDashboardData(
        totalRevenue: summary.todaySales,
        totalExpenses: summary.todayExpenses,
        netProfit: summary.todayProfit,
        todayProfit: summary.todayProfit,
        monthlySales: summary.monthlySales,
        monthlyProfit: summary.monthlyProfit,
        salesDue: summary.totalSalesDue,
        purchaseDue: summary.totalPurchaseDue,
        todayDeposits: summary.todayDeposits,
        salesCount: summary.todaySalesCount,
        expensesCount: summary.todayPurchasesCount,
        inStockCount: inStock,
        lowStockCount: summary.lowStockCount,
        outOfStockCount: summary.outOfStockCount,
        totalProducts: summary.totalProducts,
        revenueTrend: const [],
        expenseTrend: const [],
        recentSales: const [],
        recentPurchases: const [],
        topProducts: const [],
      );

      emit(HomeLoaded(data));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }
}
