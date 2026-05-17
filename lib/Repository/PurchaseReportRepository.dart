import 'package:deep_manage_app/ApiService/PurchaseReportApi/PurchaseReportApi.dart';
import 'package:deep_manage_app/Model/PurchaseReport/PurchaseReportModel.dart';

class PurchaseReportRepository {
  final PurchaseReportApi purchaseReportApi;

  PurchaseReportRepository({required this.purchaseReportApi});

  Future<PurchaseReportModel> getReport({
    String? startDate,
    String? endDate,
    int? warehouseId,
    String? supplierId,
    String? purchasedById,
    int? productId,
    int? paymentTypeId,
    String? reference,
  }) {
    return purchaseReportApi.getPurchaseReport(
      startDate: startDate,
      endDate: endDate,
      warehouseId: warehouseId,
      supplierId: supplierId,
      purchasedById: purchasedById,
      productId: productId,
      paymentTypeId: paymentTypeId,
      reference: reference
    );
  }
}
