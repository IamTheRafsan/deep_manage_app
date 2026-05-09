import 'package:deep_manage_app/Model/PurchaseReport/PurchaseReportModel.dart';

abstract class PurchaseReportState {}

class PurchaseReportInitial extends PurchaseReportState {}

class PurchaseReportLoading extends PurchaseReportState {}

class PurchaseReportLoaded extends PurchaseReportState {
  final PurchaseReportModel report;

  PurchaseReportLoaded(this.report);
}

class PurchaseReportError extends PurchaseReportState {
  final String message;

  PurchaseReportError(this.message);
}
