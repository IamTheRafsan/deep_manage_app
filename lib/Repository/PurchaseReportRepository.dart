import 'package:deep_manage_app/ApiService/PurchaseReport/PurchaseReportApi.dart';
import 'package:deep_manage_app/Model/PurchaseReport/PurchaseReportModel.dart';

class PurchaseReportRepository {
  final PurchaseReportApi purchaseReportApi;

  PurchaseReportRepository({required this.purchaseReportApi});

  Future<PurchaseReportModel> getReport() {
    return purchaseReportApi.getPurchaseReport();
  }

  Future<PurchaseReportModel> getReportByDate({
    required String startDate,
    required String endDate,
  }) {
    return purchaseReportApi.getPurchaseReportByDate(startDate, endDate);
  }

  Future<PurchaseReportModel> getReportByWarehouse({required int warehouseId}) {
    return purchaseReportApi.getPurchaseReportByWarehouse(warehouseId);
  }

  Future<PurchaseReportModel> getReportBySupplier({
    required String supplierId,
  }) {
    return purchaseReportApi.getPurchaseReportBySupplier(supplierId);
  }

  Future<PurchaseReportModel> getReportByPurchasedBy({required String userId}) {
    return purchaseReportApi.getPurchaseReportByPurchasedBy(userId);
  }

  Future<PurchaseReportModel> getReportByProduct({required int productId}) {
    return purchaseReportApi.getPurchaseReportByProduct(productId);
  }

  Future<PurchaseReportModel> getReportByPaymentType({
    required int paymentTypeId,
  }) {
    return purchaseReportApi.getPurchaseReportByPaymentType(paymentTypeId);
  }

  Future<PurchaseReportModel> getReportByDateAndWarehouse({
    required String startDate,
    required String endDate,
    required int warehouseId,
  }) {
    return purchaseReportApi.getPurchaseReportByDateAndWarehouse(
      startDate,
      endDate,
      warehouseId,
    );
  }

  Future<PurchaseReportModel> getReportByDateAndSupplier({
    required String startDate,
    required String endDate,
    required String supplierId,
  }) {
    return purchaseReportApi.getPurchaseReportByDateAndSupplier(
      startDate,
      endDate,
      supplierId,
    );
  }

  Future<PurchaseReportModel> getReportByDateAndPurchasedBy({
    required String startDate,
    required String endDate,
    required String userId,
  }) {
    return purchaseReportApi.getPurchaseReportByDateAndPurchasedBy(
      startDate,
      endDate,
      userId,
    );
  }

  Future<PurchaseReportModel> getReportByDateAndPaymentType({
    required String startDate,
    required String endDate,
    required int paymentTypeId,
  }) {
    return purchaseReportApi.getPurchaseReportByDateAndPaymentType(
      startDate,
      endDate,
      paymentTypeId,
    );
  }
}
