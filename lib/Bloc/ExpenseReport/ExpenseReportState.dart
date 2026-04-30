import 'package:deep_manage_app/Model/Report/ExpenseReportModel.dart';

abstract class ExpenseReportState {}

class ExpenseReportInitial extends ExpenseReportState {}

class ExpenseReportLoading extends ExpenseReportState {}

class ExpenseReportLoaded extends ExpenseReportState {
  final ExpenseReportModel report;

  ExpenseReportLoaded(this.report);
}

class ExpenseReportError extends ExpenseReportState {
  final String message;

  ExpenseReportError(this.message);
}
