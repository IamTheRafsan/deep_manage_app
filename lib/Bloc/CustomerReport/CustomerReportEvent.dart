abstract class CustomerReportEvent {}

class LoadCustomerReport extends CustomerReportEvent {}

class LoadCustomerReportByCustomer extends CustomerReportEvent {
  final String customerId;

  LoadCustomerReportByCustomer({required this.customerId});
}

class LoadCustomerReportByDate extends CustomerReportEvent {
  final String startDate;
  final String endDate;

  LoadCustomerReportByDate({required this.startDate, required this.endDate});
}

class LoadCustomerReportByCustomerAndDate extends CustomerReportEvent {
  final String customerId;
  final String startDate;
  final String endDate;

  LoadCustomerReportByCustomerAndDate({
    required this.customerId,
    required this.startDate,
    required this.endDate,
  });
}
