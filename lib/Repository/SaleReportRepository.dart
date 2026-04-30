import 'package:deep_manage_app/ApiService/SaleReport/SaleReportApi.dart';
import 'package:deep_manage_app/Model/Report/SaleReportModel.dart';

class SaleReportRepository {
  final SaleReportApi saleReportApi;

  SaleReportRepository({required this.saleReportApi});

  Future<SaleReportModel> getReport() {
    return saleReportApi.getSaleReport();
  }
}
