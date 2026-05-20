abstract class CustomerReportEvent {}

class LoadCustomerReport extends CustomerReportEvent {

  final String reportType;

  final String? customerId;
  final String? startDate;
  final String? endDate;

  LoadCustomerReport({
    required this.reportType,
    this.customerId,
    this.startDate,
    this.endDate,
  });
}
