// lib/bloc/home/home_state.dart
import 'package:equatable/equatable.dart';

import '../../Model/Dashboard/DashboardModel.dart';

abstract class HomeScreenState extends Equatable {
  const HomeScreenState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeScreenState {
  const HomeInitial();
}

class HomeLoading extends HomeScreenState {
  const HomeLoading();
}

class HomeLoaded extends HomeScreenState {
  final HomeDashboardData data;

  const HomeLoaded(this.data);

  @override
  List<Object?> get props => [data];
}

class HomeError extends HomeScreenState {
  final String message;

  const HomeError(this.message);

  @override
  List<Object?> get props => [message];
}

class HomeDashboardData {
  final double totalRevenue;
  final double totalExpenses;
  final double todayProfit;
  final double monthlySales;
  final double monthlyProfit;
  final double salesDue;
  final double purchaseDue;
  final double todayDeposits;
  final int salesCount;
  final int inStockCount;
  final int lowStockCount;
  final int outOfStockCount;
  final int totalProducts;
  final int totalCategories;
  final int totalBrands;
  final int setup;
  final List<double> revenueTrend;
  final List<RecentTransaction> recentSales;
  final List<RecentTransaction> recentPurchases;
  final List<TopProductSummary> topProducts;
  final List<LowStockAlert> lowStockAlerts;

  HomeDashboardData({
    required this.totalRevenue,
    required this.totalExpenses,
    required this.todayProfit,
    required this.monthlySales,
    required this.monthlyProfit,
    required this.salesDue,
    required this.purchaseDue,
    this.todayDeposits = 0.0,
    required this.salesCount,
    required this.inStockCount,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.totalProducts,
    this.totalCategories = 0,
    this.totalBrands = 0,
    this.setup = 0,
    required this.revenueTrend,
    required this.recentSales,
    required this.recentPurchases,
    required this.topProducts,
    required this.lowStockAlerts,
  });
}