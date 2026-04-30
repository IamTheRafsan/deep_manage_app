import 'package:deep_manage_app/ApiService/SupplierReport/SupplierReportApi.dart';
import 'package:deep_manage_app/Model/Report/SupplierReportModel.dart';

class SupplierReportRepository {
  final SupplierReportApi supplierReportApi;

  SupplierReportRepository({required this.supplierReportApi});

  Future<List<SupplierReportModel>> getReport() {
    return supplierReportApi.getSupplierReport();
  }
}
