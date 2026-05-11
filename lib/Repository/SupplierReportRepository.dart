import '../../Model/SupplierReport/SupplierReportModel.dart';
import '../ApiService/SupplierReport/SupplierReportApi.dart';

class SupplierReportRepository {
  final SupplierReportApi supplierReportApi;

  SupplierReportRepository({
    required this.supplierReportApi,
  });

  Future<List<SupplierReportDetailsModel>> getSupplierReportDetails({
    String? supplierId,
    int? productId,
    String? startDate,
    String? endDate,
  }) {
    return supplierReportApi.getSupplierReportDetails(
      supplierId: supplierId,
      productId: productId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  Future<List<SupplierReportSummaryModel>> getSupplierReportSummary({
    String? supplierId,
    int? productId,
    String? startDate,
    String? endDate,
  }) {
    return supplierReportApi.getSupplierReportSummary(
      supplierId: supplierId,
      productId: productId,
      startDate: startDate,
      endDate: endDate,
    );
  }
}