import 'package:deep_manage_app/Model/Report/SaleReportModel.dart';

abstract class SaleReportState {}

class SaleReportInitial extends SaleReportState {}

class SaleReportLoading extends SaleReportState {}

class SaleReportLoaded extends SaleReportState {
  final SaleReportModel report;

  SaleReportLoaded(this.report);
}

class SaleReportError extends SaleReportState {
  final String message;

  SaleReportError(this.message);
}
