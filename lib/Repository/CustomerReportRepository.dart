import 'package:deep_manage_app/ApiService/CustomerReport/CustomerReportApi.dart';
import 'package:deep_manage_app/Model/CustomerReport/CustomerReportModel.dart';

class CustomerReportRepository {
  final CustomerReportApi customerReportApi;

  CustomerReportRepository({
    required this.customerReportApi,
  });

  Future<List<CustomerReportModel>> getReport({
    String? customerId,
    int? outletId,
    int? paymentTypeId,
    String? startDate,
    String? endDate,
  }) {
    return customerReportApi.getCustomerReport(
      customerId: customerId,
      outletId: outletId,
      paymentTypeId: paymentTypeId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  Future<List<CustomerSummaryModel>> getSummaryReport({
    String? customerId,
    int? outletId,
    int? paymentTypeId,
    String? startDate,
    String? endDate,
  }) {
    return customerReportApi.getCustomerSummaryReport(
      customerId: customerId,
      outletId: outletId,
      paymentTypeId: paymentTypeId,
      startDate: startDate,
      endDate: endDate,
    );
  }
}