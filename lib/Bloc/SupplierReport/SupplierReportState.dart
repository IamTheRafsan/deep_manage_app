import '../../Model/SupplierReport/SupplierReportModel.dart';

abstract class SupplierReportState {}

class SupplierReportInitial extends SupplierReportState {}

class SupplierReportLoading extends SupplierReportState {}

class SupplierReportDetailsLoaded extends SupplierReportState {
  final List<SupplierReportDetailsModel> details;

  SupplierReportDetailsLoaded(this.details);
}

class SupplierReportSummaryLoaded extends SupplierReportState {
  final List<SupplierReportSummaryModel> summary;

  SupplierReportSummaryLoaded(this.summary);
}

class SupplierReportError extends SupplierReportState {
  final String message;

  SupplierReportError(this.message);
}