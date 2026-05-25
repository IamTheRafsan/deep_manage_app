import 'package:json_annotation/json_annotation.dart';

part 'ProfitLossReportModel.g.dart';

@JsonSerializable()
class ProfitLossReportModel {
  final String? startDate;
  final String? endDate;

  // Revenue Section
  final double totalRevenue;
  final int totalSalesCount;
  final double averageSaleValue;

  // COGS Section
  final double totalCogs;
  final int totalPurchasesCount;
  final double averagePurchaseValue;

  // Gross Profit
  final double grossProfit;
  final double grossProfitMargin;

  // Operating Expenses
  final double totalExpenses;
  final int totalExpensesCount;
  final double averageExpense;

  // Operating Profit
  final double operatingProfit;
  final double operatingProfitMargin;

  // Other Income
  final double totalDeposits;
  final int totalDepositsCount;
  final double averageDeposit;

  // Net Profit
  final double netProfit;
  final double netProfitMargin;

  // Breakdowns
  final List<ExpenseBreakdownDto> expenseBreakdown;
  final List<DepositBreakdownDto> depositBreakdown;

  ProfitLossReportModel({
    this.startDate,
    this.endDate,
    required this.totalRevenue,
    required this.totalSalesCount,
    required this.averageSaleValue,
    required this.totalCogs,
    required this.totalPurchasesCount,
    required this.averagePurchaseValue,
    required this.grossProfit,
    required this.grossProfitMargin,
    required this.totalExpenses,
    required this.totalExpensesCount,
    required this.averageExpense,
    required this.operatingProfit,
    required this.operatingProfitMargin,
    required this.totalDeposits,
    required this.totalDepositsCount,
    required this.averageDeposit,
    required this.netProfit,
    required this.netProfitMargin,
    required this.expenseBreakdown,
    required this.depositBreakdown,
  });

  factory ProfitLossReportModel.fromJson(Map<String, dynamic> json) =>
      _$ProfitLossReportModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProfitLossReportModelToJson(this);
}

@JsonSerializable()
class ExpenseBreakdownDto {
  final int categoryId;
  final String categoryName;
  final double totalAmount;
  final int count;

  ExpenseBreakdownDto({
    required this.categoryId,
    required this.categoryName,
    required this.totalAmount,
    required this.count,
  });

  factory ExpenseBreakdownDto.fromJson(Map<String, dynamic> json) =>
      _$ExpenseBreakdownDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseBreakdownDtoToJson(this);
}

@JsonSerializable()
class DepositBreakdownDto {
  final int categoryId;
  final String categoryName;
  final double totalAmount;
  final int count;

  DepositBreakdownDto({
    required this.categoryId,
    required this.categoryName,
    required this.totalAmount,
    required this.count,
  });

  factory DepositBreakdownDto.fromJson(Map<String, dynamic> json) =>
      _$DepositBreakdownDtoFromJson(json);

  Map<String, dynamic> toJson() => _$DepositBreakdownDtoToJson(this);
}