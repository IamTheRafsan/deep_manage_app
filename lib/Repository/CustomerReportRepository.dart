import 'package:deep_manage_app/ApiService/CustomerReport/CustomerReportApi.dart';
import 'package:deep_manage_app/Model/Report/CustomerReportModel.dart';

class CustomerReportRepository {
  final CustomerReportApi customerReportApi;

  CustomerReportRepository({required this.customerReportApi});

  Future<List<CustomerReportModel>> getReport() {
    return customerReportApi.getCustomerReport();
  }
}
