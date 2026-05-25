import 'package:equatable/equatable.dart';
import '../../Model/ProfitLossReport/ProfitLossReportModel.dart';

abstract class ProfitLossReportState extends Equatable {
  const ProfitLossReportState();

  @override
  List<Object?> get props => [];
}

class ProfitLossReportInitial extends ProfitLossReportState {
  const ProfitLossReportInitial();
}

class ProfitLossReportLoading extends ProfitLossReportState {
  const ProfitLossReportLoading();
}

class ProfitLossReportLoaded extends ProfitLossReportState {
  final ProfitLossReportModel report;

  const ProfitLossReportLoaded(this.report);

  @override
  List<Object?> get props => [report];
}

class ProfitLossReportError extends ProfitLossReportState {
  final String message;

  const ProfitLossReportError(this.message);

  @override
  List<Object?> get props => [message];
}