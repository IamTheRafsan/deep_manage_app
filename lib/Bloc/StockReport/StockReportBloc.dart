import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Repository/StockReportRepository.dart';
import 'StockReportEvent.dart';
import 'StockReportState.dart';


class StockReportBloc extends Bloc<StockReportEvent, StockReportState> {
  final StockReportRepository stockReportRepository;

  StockReportBloc({required this.stockReportRepository})
      : super(StockReportInitial()) {
    on<LoadStockReport>(_loadStockReport);
    on<LoadDeadStockReport>(_loadDeadStockReport);
  }

  Future<void> _loadStockReport(
      LoadStockReport event,
      Emitter<StockReportState> emit,
      ) async {
    if (!event.isLoadingMore) {
      emit(const StockReportLoading());
    }

    try {
      final report = await stockReportRepository.getStockReport(
        warehouseId: event.warehouseId,
        outletId: event.outletId,
        categoryId: event.categoryId,
        status: event.status,
        page: event.page ?? 0,
        size: event.size ?? 20,
      );

      emit(StockReportLoaded(
        report: report,
        hasMore: !report.last && report.content.isNotEmpty,
        isLoadingMore: event.isLoadingMore,
      ));
    } catch (e) {
      emit(StockReportError(e.toString()));
    }
  }

  Future<void> _loadDeadStockReport(
      LoadDeadStockReport event,
      Emitter<StockReportState> emit,
      ) async {
    if (!event.isLoadingMore) {
      emit(const StockReportLoading());
    }

    try {
      final report = await stockReportRepository.getDeadStockReport(
        warehouseId: event.warehouseId,
        outletId: event.outletId,
        categoryId: event.categoryId,
        status: event.status,
        daysThreshold: event.daysThreshold,
        page: event.page ?? 0,
        size: event.size ?? 20,
      );

      emit(StockReportLoaded(
        report: report,
        hasMore: !report.last && report.content.isNotEmpty,
        isLoadingMore: event.isLoadingMore,
      ));
    } catch (e) {
      emit(StockReportError(e.toString()));
    }
  }
}