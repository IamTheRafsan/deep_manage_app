import 'package:deep_manage_app/Model/customerReport/CustomerReportModel.dart';

abstract class CustomerReportState {}

class CustomerReportInitial extends CustomerReportState {}

class CustomerReportLoading extends CustomerReportState {}

class CustomerReportLoaded extends CustomerReportState {
  final List<CustomerReportModel> report;

  CustomerReportLoaded(this.report);
}

class CustomerReportError extends CustomerReportState {
  final String message;

  CustomerReportError(this.message);
}
