import 'package:deep_manage_app/Model/CustomerReport/CustomerReportModel.dart';

abstract class CustomerReportState {}

class CustomerReportInitial extends CustomerReportState {}

class CustomerReportLoading extends CustomerReportState {}

class CustomerReportSummaryLoaded
    extends CustomerReportState {

  final List<CustomerSummaryModel> summary;

  CustomerReportSummaryLoaded(this.summary);
}

class CustomerReportDetailsLoaded
    extends CustomerReportState {

  final List<CustomerReportModel> details;

  CustomerReportDetailsLoaded(this.details);
}

class CustomerReportError extends CustomerReportState {

  final String message;

  CustomerReportError(this.message);
}