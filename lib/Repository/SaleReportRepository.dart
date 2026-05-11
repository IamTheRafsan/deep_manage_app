import '../../Model/SaleReport/SaleReportModel.dart';
import '../ApiService/SaleReport/SaleReportApi.dart';

class SaleReportRepository {
  final SaleReportApi saleReportApi;

  SaleReportRepository({
    required this.saleReportApi,
  });

  Future<SaleReportResponseModel> getAllSalesReport() {
    return saleReportApi.getAllSalesReport();
  }

  Future<SaleReportResponseModel> getSalesByDateRange({
    required String startDate,
    required String endDate,
  }) {
    return saleReportApi.getSalesByDateRange(
      startDate: startDate,
      endDate: endDate,
    );
  }

  Future<SaleReportResponseModel> getSalesByOutlet(int outletId) {
    return saleReportApi.getSalesByOutlet(outletId: outletId);
  }

  Future<SaleReportResponseModel> getSalesByCustomer(String customerId) {
    return saleReportApi.getSalesByCustomer(customerId: customerId);
  }

  Future<SaleReportResponseModel> getSalesBySoldBy(String soldById) {
    return saleReportApi.getSalesBySoldBy(soldById: soldById);
  }

  Future<SaleReportResponseModel> getSalesByProduct(int productId) {
    return saleReportApi.getSalesByProduct(productId: productId);
  }

  Future<SaleReportResponseModel> getSalesByPaymentType(int paymentTypeId) {
    return saleReportApi.getSalesByPaymentType(
      paymentTypeId: paymentTypeId,
    );
  }

  Future<SaleReportResponseModel> getSalesByDateRangeAndOutlet({
    required String startDate,
    required String endDate,
    required int outletId,
  }) {
    return saleReportApi.getSalesByDateRangeAndOutlet(
      startDate: startDate,
      endDate: endDate,
      outletId: outletId,
    );
  }

  Future<SaleReportResponseModel> getSalesByDateRangeAndCustomer({
    required String startDate,
    required String endDate,
    required String customerId,
  }) {
    return saleReportApi.getSalesByDateRangeAndCustomer(
      startDate: startDate,
      endDate: endDate,
      customerId: customerId,
    );
  }

  Future<SaleReportResponseModel> getSalesByDateRangeAndSoldBy({
    required String startDate,
    required String endDate,
    required String soldById,
  }) {
    return saleReportApi.getSalesByDateRangeAndSoldBy(
      startDate: startDate,
      endDate: endDate,
      soldById: soldById,
    );
  }

  Future<SaleReportResponseModel> getSalesByDateRangeAndPaymentType({
    required String startDate,
    required String endDate,
    required int paymentTypeId,
  }) {
    return saleReportApi.getSalesByDateRangeAndPaymentType(
      startDate: startDate,
      endDate: endDate,
      paymentTypeId: paymentTypeId,
    );
  }
}