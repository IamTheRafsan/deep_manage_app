import 'package:equatable/equatable.dart';

abstract class ProfitLossReportEvent extends Equatable {
  const ProfitLossReportEvent();

  @override
  List<Object?> get props => [];
}

class LoadProfitLossReport extends ProfitLossReportEvent {
  final String? startDate;
  final String? endDate;
  final int? outletId;
  final int? warehouseId;
  final int? expenseCategoryId;
  final int? depositCategoryId;

  const LoadProfitLossReport({
    this.startDate,
    this.endDate,
    this.outletId,
    this.warehouseId,
    this.expenseCategoryId,
    this.depositCategoryId,
  });

  @override
  List<Object?> get props => [
    startDate,
    endDate,
    outletId,
    warehouseId,
    expenseCategoryId,
    depositCategoryId,
  ];
}