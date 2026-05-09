import 'package:deep_manage_app/ApiService/CustomerReport/CustomerReportApi.dart';
import 'package:deep_manage_app/Model/customerReport/CustomerReportModel.dart';

class CustomerReportRepository {
  final CustomerReportApi customerReportApi;

  CustomerReportRepository({required this.customerReportApi});

  Future<List<CustomerReportModel>> getReport({
    String? customerId,
    String? startDate,
    String? endDate,
  }) {
    return customerReportApi.getCustomerReport(
      customerId: customerId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  Future<List<CustomerSummaryModel>> getSummaryReport({
    String? startDate,
    String? endDate,
  }) {
    return customerReportApi.getCustomerSummaryReport(
      startDate: startDate,
      endDate: endDate,
    );
  }
}
