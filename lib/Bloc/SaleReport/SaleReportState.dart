import 'package:equatable/equatable.dart';

import '../../Model/SaleReport/SaleReportModel.dart';

abstract class SaleReportState extends Equatable {
  const SaleReportState();

  @override
  List<Object?> get props => [];
}

class SaleReportInitial extends SaleReportState {
  const SaleReportInitial();
}

class SaleReportLoading extends SaleReportState {
  const SaleReportLoading();
}

class SaleReportLoaded extends SaleReportState {
  final SaleReportResponseModel report;

  const SaleReportLoaded(this.report);

  @override
  List<Object?> get props => [report];
}

class SaleReportError extends SaleReportState {
  final String message;

  const SaleReportError(this.message);

  @override
  List<Object?> get props => [message];
}