abstract class SupplierReportEvent {}

class LoadSupplierReportDetails extends SupplierReportEvent {
  final String? supplierId;
  final int? productId;
  final String? startDate;
  final String? endDate;

  LoadSupplierReportDetails({
    this.supplierId,
    this.productId,
    this.startDate,
    this.endDate,
  });
}

class LoadSupplierReportSummary extends SupplierReportEvent {
  final String? supplierId;
  final int? productId;
  final String? startDate;
  final String? endDate;

  LoadSupplierReportSummary({
    this.supplierId,
    this.productId,
    this.startDate,
    this.endDate,
  });
}