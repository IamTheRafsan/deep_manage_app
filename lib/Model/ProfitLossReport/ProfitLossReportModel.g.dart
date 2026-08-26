// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ProfitLossReportModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfitLossReportModel _$ProfitLossReportModelFromJson(
  Map<String, dynamic> json,
) => ProfitLossReportModel(
  startDate: json['startDate'] as String?,
  endDate: json['endDate'] as String?,
  grossRevenue: (json['grossRevenue'] as num).toDouble(),
  totalSalesCount: (json['totalSalesCount'] as num).toInt(),
  averageSaleValue: (json['averageSaleValue'] as num).toDouble(),
  totalSaleReturns: (json['totalSaleReturns'] as num).toDouble(),
  totalSaleReturnsCount: (json['totalSaleReturnsCount'] as num).toInt(),
  totalRevenue: (json['totalRevenue'] as num).toDouble(),
  totalCogs: (json['totalCogs'] as num).toDouble(),
  totalPurchasesCount: (json['totalPurchasesCount'] as num).toInt(),
  totalPurchaseReturns: (json['totalPurchaseReturns'] as num).toDouble(),
  averagePurchaseValue: (json['averagePurchaseValue'] as num).toDouble(),
  grossProfit: (json['grossProfit'] as num).toDouble(),
  grossProfitMargin: (json['grossProfitMargin'] as num).toDouble(),
  totalExpenses: (json['totalExpenses'] as num).toDouble(),
  totalExpensesCount: (json['totalExpensesCount'] as num).toInt(),
  averageExpense: (json['averageExpense'] as num).toDouble(),
  operatingProfit: (json['operatingProfit'] as num).toDouble(),
  operatingProfitMargin: (json['operatingProfitMargin'] as num).toDouble(),
  totalDeposits: (json['totalDeposits'] as num).toDouble(),
  totalDepositsCount: (json['totalDepositsCount'] as num).toInt(),
  averageDeposit: (json['averageDeposit'] as num).toDouble(),
  netProfit: (json['netProfit'] as num).toDouble(),
  netProfitMargin: (json['netProfitMargin'] as num).toDouble(),
  expenseBreakdown: (json['expenseBreakdown'] as List<dynamic>)
      .map((e) => ExpenseBreakdownDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  depositBreakdown: (json['depositBreakdown'] as List<dynamic>)
      .map((e) => DepositBreakdownDto.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ProfitLossReportModelToJson(
  ProfitLossReportModel instance,
) => <String, dynamic>{
  'startDate': instance.startDate,
  'endDate': instance.endDate,
  'grossRevenue': instance.grossRevenue,
  'totalSalesCount': instance.totalSalesCount,
  'averageSaleValue': instance.averageSaleValue,
  'totalSaleReturns': instance.totalSaleReturns,
  'totalSaleReturnsCount': instance.totalSaleReturnsCount,
  'totalRevenue': instance.totalRevenue,
  'totalCogs': instance.totalCogs,
  'totalPurchasesCount': instance.totalPurchasesCount,
  'totalPurchaseReturns': instance.totalPurchaseReturns,
  'averagePurchaseValue': instance.averagePurchaseValue,
  'grossProfit': instance.grossProfit,
  'grossProfitMargin': instance.grossProfitMargin,
  'totalExpenses': instance.totalExpenses,
  'totalExpensesCount': instance.totalExpensesCount,
  'averageExpense': instance.averageExpense,
  'operatingProfit': instance.operatingProfit,
  'operatingProfitMargin': instance.operatingProfitMargin,
  'totalDeposits': instance.totalDeposits,
  'totalDepositsCount': instance.totalDepositsCount,
  'averageDeposit': instance.averageDeposit,
  'netProfit': instance.netProfit,
  'netProfitMargin': instance.netProfitMargin,
  'expenseBreakdown': instance.expenseBreakdown,
  'depositBreakdown': instance.depositBreakdown,
};

ExpenseBreakdownDto _$ExpenseBreakdownDtoFromJson(Map<String, dynamic> json) =>
    ExpenseBreakdownDto(
      categoryId: (json['categoryId'] as num).toInt(),
      categoryName: json['categoryName'] as String,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      count: (json['count'] as num).toInt(),
    );

Map<String, dynamic> _$ExpenseBreakdownDtoToJson(
  ExpenseBreakdownDto instance,
) => <String, dynamic>{
  'categoryId': instance.categoryId,
  'categoryName': instance.categoryName,
  'totalAmount': instance.totalAmount,
  'count': instance.count,
};

DepositBreakdownDto _$DepositBreakdownDtoFromJson(Map<String, dynamic> json) =>
    DepositBreakdownDto(
      categoryId: (json['categoryId'] as num).toInt(),
      categoryName: json['categoryName'] as String,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      count: (json['count'] as num).toInt(),
    );

Map<String, dynamic> _$DepositBreakdownDtoToJson(
  DepositBreakdownDto instance,
) => <String, dynamic>{
  'categoryId': instance.categoryId,
  'categoryName': instance.categoryName,
  'totalAmount': instance.totalAmount,
  'count': instance.count,
};
