class ProfitLossReportModel {
  final String? startDate;
  final String? endDate;

  final double totalRevenue;
  final int totalSalesCount;

  final double totalCogs;
  final int totalPurchasesCount;

  final double grossProfit;
  final double grossProfitMargin;

  final double totalExpenses;
  final int totalExpensesCount;

  final double totalDeposits;
  final int totalDepositsCount;

  final double netProfit;
  final double netProfitMargin;

  final List<BreakdownModel> expenseBreakdown;
  final List<BreakdownModel> depositBreakdown;

  ProfitLossReportModel({
    this.startDate,
    this.endDate,
    required this.totalRevenue,
    required this.totalSalesCount,
    required this.totalCogs,
    required this.totalPurchasesCount,
    required this.grossProfit,
    required this.grossProfitMargin,
    required this.totalExpenses,
    required this.totalExpensesCount,
    required this.totalDeposits,
    required this.totalDepositsCount,
    required this.netProfit,
    required this.netProfitMargin,
    required this.expenseBreakdown,
    required this.depositBreakdown,
  });

  factory ProfitLossReportModel.fromJson(Map<String, dynamic> json) {
    return ProfitLossReportModel(
      startDate: json['startDate'],
      endDate: json['endDate'],

      totalRevenue: (json['totalRevenue'] ?? 0).toDouble(),
      totalSalesCount: json['totalSalesCount'] ?? 0,

      totalCogs: (json['totalCogs'] ?? 0).toDouble(),
      totalPurchasesCount: json['totalPurchasesCount'] ?? 0,

      grossProfit: (json['grossProfit'] ?? 0).toDouble(),
      grossProfitMargin:
      (json['grossProfitMargin'] ?? 0).toDouble(),

      totalExpenses: (json['totalExpenses'] ?? 0).toDouble(),
      totalExpensesCount: json['totalExpensesCount'] ?? 0,

      totalDeposits: (json['totalDeposits'] ?? 0).toDouble(),
      totalDepositsCount: json['totalDepositsCount'] ?? 0,

      netProfit: (json['netProfit'] ?? 0).toDouble(),
      netProfitMargin:
      (json['netProfitMargin'] ?? 0).toDouble(),

      expenseBreakdown:
      (json['expenseBreakdown'] as List<dynamic>? ?? [])
          .map((e) => BreakdownModel.fromJson(e))
          .toList(),

      depositBreakdown:
      (json['depositBreakdown'] as List<dynamic>? ?? [])
          .map((e) => BreakdownModel.fromJson(e))
          .toList(),
    );
  }
}

class BreakdownModel {
  final int categoryId;
  final String categoryName;
  final double totalAmount;
  final int count;

  BreakdownModel({
    required this.categoryId,
    required this.categoryName,
    required this.totalAmount,
    required this.count,
  });

  factory BreakdownModel.fromJson(Map<String, dynamic> json) {
    return BreakdownModel(
      categoryId: json['categoryId'] ?? 0,
      categoryName: json['categoryName'] ?? '',
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      count: json['count'] ?? 0,
    );
  }
}