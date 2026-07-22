import 'package:equatable/equatable.dart';

abstract class StockReportEvent extends Equatable {
  const StockReportEvent();

  @override
  List<Object?> get props => [];
}

class LoadStockReport extends StockReportEvent {
  final int? warehouseId;
  final int? outletId;
  final int? categoryId;
  final String? status;
  final int? page;
  final int? size;
  final bool isLoadingMore;

  const LoadStockReport({
    this.warehouseId,
    this.outletId,
    this.categoryId,
    this.status,
    this.page,
    this.size,
    this.isLoadingMore = false,
  });

  @override
  List<Object?> get props => [
    warehouseId,
    outletId,
    categoryId,
    status,
    page,
    size,
    isLoadingMore,
  ];
}

class LoadDeadStockReport extends StockReportEvent {
  final int? warehouseId;
  final int? outletId;
  final int? categoryId;
  final String? status;
  final int? daysThreshold;
  final int? page;
  final int? size;
  final bool isLoadingMore;

  const LoadDeadStockReport({
    this.warehouseId,
    this.outletId,
    this.categoryId,
    this.status,
    this.daysThreshold,
    this.page,
    this.size,
    this.isLoadingMore = false,
  });

  @override
  List<Object?> get props => [
    warehouseId,
    outletId,
    categoryId,
    status,
    daysThreshold,
    page,
    size,
    isLoadingMore,
  ];
}