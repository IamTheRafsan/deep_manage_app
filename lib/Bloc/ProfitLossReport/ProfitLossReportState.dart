
import '../../Model/ProfitLossReport/ProfitLossReportModel.dart';

abstract class ProfitLossReportState {}

class ProfitLossReportInitial extends ProfitLossReportState {}

class ProfitLossReportLoading extends ProfitLossReportState {}

class ProfitLossReportLoaded extends ProfitLossReportState {
  final ProfitLossReportModel report;

  ProfitLossReportLoaded(this.report);
}

class ProfitLossReportError extends ProfitLossReportState {
  final String message;

  ProfitLossReportError(this.message);
}