import '../../Model/SaleReport/SaleReportModel.dart';
import '../ApiService/SaleReportApi/SaleReportApi.dart';

class SaleReportRepository {
  final SaleReportApi saleReportApi;

  SaleReportRepository({
    required this.saleReportApi,
  });

  Future<SaleReportResponseModel> getReport({
    String? startDate,
    String? endDate,
    int? outletId,
    String? customerId,
    String? soldById,
    int? productId,
    int? paymentTypeId,
  }) {
    return saleReportApi.getSaleReport(
      startDate: startDate,
      endDate: endDate,
      outletId: outletId,
      customerId: customerId,
      soldById: soldById,
      productId: productId,
      paymentTypeId: paymentTypeId,
    );
  }
}