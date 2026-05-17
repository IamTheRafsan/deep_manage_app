abstract class SupplierReportEvent {}

class LoadSupplierReport extends SupplierReportEvent {
  final String reportType;
  final String? supplierId;
  final int? productId;
  final String? startDate;
  final String? endDate;

  LoadSupplierReport({
    this.reportType = "Summary",
    this.supplierId,
    this.productId,
    this.startDate,
    this.endDate,
  });
}