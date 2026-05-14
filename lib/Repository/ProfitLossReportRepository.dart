
import '../../Model/ProfitLossReport/ProfitLossReportModel.dart';
import '../ApiService/ProfitLossReportApi/ProfitLossReportApi.dart';

class ProfitLossReportRepository {
  final ProfitLossReportApi profitLossReportApi;

  ProfitLossReportRepository({
    required this.profitLossReportApi,
  });

  //Overall Reports
  Future<ProfitLossReportModel> getOverallProfitLoss() {
    return profitLossReportApi.getOverallProfitLoss();
  }

  //Date Range Reports
  Future<ProfitLossReportModel> getProfitLossByDateRange({
    required String startDate,
    required String endDate,
  }) {
    return profitLossReportApi.getProfitLossByDateRange(
      startDate,
      endDate,
    );
  }

  //Outlet Reports
  Future<ProfitLossReportModel> getProfitLossByOutlet({
    required int outletId,
  }) {
    return profitLossReportApi.getProfitLossByOutlet(
      outletId,
    );
  }

  //Date + Outlet Reports
  Future<ProfitLossReportModel> getProfitLossByDateAndOutlet({
    required String startDate,
    required String endDate,
    required int outletId,
  }) {
    return profitLossReportApi.getProfitLossByDateAndOutlet(
      startDate,
      endDate,
      outletId,
    );
  }
}