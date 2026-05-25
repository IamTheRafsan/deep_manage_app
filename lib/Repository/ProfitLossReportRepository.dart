
import '../../Model/ProfitLossReport/ProfitLossReportModel.dart';
import '../ApiService/ProfitLossReportApi/ProfitLossReportApi.dart';

class ProfitLossReportRepository {
  final ProfitLossReportApi profitLossReportApi;

  ProfitLossReportRepository({required this.profitLossReportApi});

  Future<ProfitLossReportModel> getReport({
    String? startDate,
    String? endDate,
    int? outletId,
    int? warehouseId,
    int? expenseCategoryId,
    int? depositCategoryId,
  }) {
    return profitLossReportApi.getProfitLossReport(
      startDate: startDate,
      endDate: endDate,
      outletId: outletId,
      warehouseId: warehouseId,
      expenseCategoryId: expenseCategoryId,
      depositCategoryId: depositCategoryId,
    );
  }
}