abstract class ProfitLossReportEvent {}

class LoadOverallProfitLoss extends ProfitLossReportEvent {}

class LoadProfitLossByDate extends ProfitLossReportEvent {
  final String startDate;
  final String endDate;

  LoadProfitLossByDate({
    required this.startDate,
    required this.endDate,
  });
}

class LoadProfitLossByOutlet extends ProfitLossReportEvent {
  final int outletId;

  LoadProfitLossByOutlet(this.outletId);
}

class LoadProfitLossByDateAndOutlet extends ProfitLossReportEvent {
  final String startDate;
  final String endDate;
  final int outletId;

  LoadProfitLossByDateAndOutlet({
    required this.startDate,
    required this.endDate,
    required this.outletId,
  });
}