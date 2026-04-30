import 'package:deep_manage_app/Model/Report/SupplierReportModel.dart';

abstract class SupplierReportState {}

class SupplierReportInitial extends SupplierReportState {}

class SupplierReportLoading extends SupplierReportState {}

class SupplierReportLoaded extends SupplierReportState {
  final List<SupplierReportModel> report;

  SupplierReportLoaded(this.report);
}

class SupplierReportError extends SupplierReportState {
  final String message;

  SupplierReportError(this.message);
}
