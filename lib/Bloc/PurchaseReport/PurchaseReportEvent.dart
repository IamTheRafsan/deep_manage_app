abstract class PurchaseReportEvent {}

class LoadPurchaseReport extends PurchaseReportEvent {}

class LoadPurchaseReportByDate extends PurchaseReportEvent {
  final String startDate;
  final String endDate;

  LoadPurchaseReportByDate({required this.startDate, required this.endDate});
}

class LoadPurchaseReportByWarehouse extends PurchaseReportEvent {
  final int warehouseId;

  LoadPurchaseReportByWarehouse({required this.warehouseId});
}

class LoadPurchaseReportBySupplier extends PurchaseReportEvent {
  final String supplierId;

  LoadPurchaseReportBySupplier({required this.supplierId});
}

class LoadPurchaseReportByPurchasedBy extends PurchaseReportEvent {
  final String userId;

  LoadPurchaseReportByPurchasedBy({required this.userId});
}

class LoadPurchaseReportByProduct extends PurchaseReportEvent {
  final int productId;

  LoadPurchaseReportByProduct({required this.productId});
}

class LoadPurchaseReportByPaymentType extends PurchaseReportEvent {
  final int paymentTypeId;

  LoadPurchaseReportByPaymentType({required this.paymentTypeId});
}

class LoadPurchaseReportByDateAndWarehouse extends PurchaseReportEvent {
  final String startDate;
  final String endDate;
  final int warehouseId;

  LoadPurchaseReportByDateAndWarehouse({
    required this.startDate,
    required this.endDate,
    required this.warehouseId,
  });
}

class LoadPurchaseReportByDateAndSupplier extends PurchaseReportEvent {
  final String startDate;
  final String endDate;
  final String supplierId;

  LoadPurchaseReportByDateAndSupplier({
    required this.startDate,
    required this.endDate,
    required this.supplierId,
  });
}

class LoadPurchaseReportByDateAndPurchasedBy extends PurchaseReportEvent {
  final String startDate;
  final String endDate;
  final String userId;

  LoadPurchaseReportByDateAndPurchasedBy({
    required this.startDate,
    required this.endDate,
    required this.userId,
  });
}

class LoadPurchaseReportByDateAndPaymentType extends PurchaseReportEvent {
  final String startDate;
  final String endDate;
  final int paymentTypeId;

  LoadPurchaseReportByDateAndPaymentType({
    required this.startDate,
    required this.endDate,
    required this.paymentTypeId,
  });
}
