// lib/bloc/home/home_state.dart
import 'package:equatable/equatable.dart';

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
  final double netProfit;
  final double todayProfit;
  final double monthlySales;
  final double monthlyProfit;
  final double salesDue;
  final double purchaseDue;
  final double todayDeposits;
  final int salesCount;
  final int expensesCount;
  final int inStockCount;
  final int lowStockCount;
  final int outOfStockCount;
  final int totalProducts;
  final List<double> revenueTrend;
  final List<double> expenseTrend;
  final List<dynamic> recentSales;
  final List<dynamic> recentPurchases;
  final List<dynamic> topProducts;

  HomeDashboardData({
    required this.totalRevenue,
    required this.totalExpenses,
    required this.netProfit,
    required this.todayProfit,
    required this.monthlySales,
    required this.monthlyProfit,
    required this.salesDue,
    required this.purchaseDue,
    this.todayDeposits = 0.0,
    required this.salesCount,
    required this.expensesCount,
    required this.inStockCount,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.totalProducts,
    required this.revenueTrend,
    required this.expenseTrend,
    required this.recentSales,
    required this.recentPurchases,
    required this.topProducts,
  });
}