import 'package:equatable/equatable.dart';

import '../../Model/StockReport/StockReportModel.dart';

abstract class StockReportState extends Equatable {
  const StockReportState();

  @override
  List<Object?> get props => [];
}

class StockReportInitial extends StockReportState {
  const StockReportInitial();
}

class StockReportLoading extends StockReportState {
  final bool isLoadingMore;

  const StockReportLoading({this.isLoadingMore = false});

  @override
  List<Object?> get props => [isLoadingMore];
}

class StockReportLoaded extends StockReportState {
  final StockReportModel report;
  final bool hasMore;
  final bool isLoadingMore;

  const StockReportLoaded({
    required this.report,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  @override
  List<Object?> get props => [report, hasMore, isLoadingMore];
}

class StockReportError extends StockReportState {
  final String message;

  const StockReportError(this.message);

  @override
  List<Object?> get props => [message];
}