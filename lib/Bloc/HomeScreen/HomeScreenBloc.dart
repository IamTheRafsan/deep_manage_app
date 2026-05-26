import 'package:flutter_bloc/flutter_bloc.dart';

import 'HomeScreenEvent.dart';
import 'HomeScreenState.dart';


class HomeScreenBloc extends Bloc<HomeScreenEvent, HomeScreenState> {
  HomeScreenBloc() : super(const HomeInitial()) {
    on<LoadHomeDashboard>(_loadDashboard);
  }

  Future<void> _loadDashboard(
      LoadHomeDashboard event,
      Emitter<HomeScreenState> emit,
      ) async {
    emit(const HomeLoading());

    try {
      // Fetch data from your APIs
      // This is where you'd call your repositories

      final data = HomeDashboardData(
        totalRevenue: 1250000,
        totalExpenses: 450000,
        netProfit: 800000,
        salesCount: 156,
        expensesCount: 43,
        inStockCount: 45,
        lowStockCount: 8,
        outOfStockCount: 12,
        totalProducts: 65,
        revenueTrend: [85000, 92000, 78000, 105000, 98000, 112000, 125000],
        expenseTrend: [32000, 28000, 35000, 30000, 33000, 29000, 31000],
        recentSales: [],
        recentPurchases: [],
        topProducts: [],
      );

      emit(HomeLoaded(data));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }
}