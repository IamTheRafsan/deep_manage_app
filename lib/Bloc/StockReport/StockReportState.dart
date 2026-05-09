import '../../Model/StockReport/StockReportModel.dart';

abstract class StockReportState {}

class StockReportInitial extends StockReportState {}

class StockReportLoading extends StockReportState {}

class StockReportLoaded extends StockReportState {
  final StockReportModel report;

  StockReportLoaded(this.report);
}

class StockReportError extends StockReportState {
  final String message;

  StockReportError(this.message);
}