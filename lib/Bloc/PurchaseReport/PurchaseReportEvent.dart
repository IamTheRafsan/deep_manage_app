abstract class PurchaseReportEvent {}

class LoadPurchaseReport extends PurchaseReportEvent {
  late final String? startDate;
  late final String? endDate;
  late final int? warehouseId;
  late final String? supplierId;
  late final String? purchasedById;
  late final int? productId;
  late final int? paymentTypeId;
  late final String? reference;

  LoadPurchaseReport({
    this.startDate,
    this.endDate,
    this.warehouseId,
    this.supplierId,
    this.purchasedById,
    this.productId,
    this.paymentTypeId,
    this.reference
  });
}
