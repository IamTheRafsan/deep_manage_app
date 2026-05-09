import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Repository/StockReportRepository.dart';
import 'StockReportEvent.dart';
import 'StockReportState.dart';

class StockReportBloc extends Bloc<StockReportEvent, StockReportState> {
  final StockReportRepository stockReportRepository;

  StockReportBloc({
    required this.stockReportRepository,
  }) : super(StockReportInitial()) {
    on<LoadAllProductsStockReport>(_loadAllProducts);
    on<LoadStockByBrand>(_loadByBrand);
    on<LoadStockByCategory>(_loadByCategory);
    on<LoadStockByStatus>(_loadByStatus);
    on<LoadStockByBrandAndCategory>(_loadByBrandAndCategory);
    on<LoadLowStockReport>(_loadLowStock);
    on<LoadOutOfStockReport>(_loadOutOfStock);
  }

  Future<void> _loadAllProducts(
      LoadAllProductsStockReport event,
      Emitter<StockReportState> emit,
      ) async {
    emit(StockReportLoading());

    try {
      final report = await stockReportRepository.getAllProductsStockReport();
      emit(StockReportLoaded(report));
    } catch (e) {
      emit(StockReportError("Failed to load stock report"));
    }
  }

  Future<void> _loadByBrand(
      LoadStockByBrand event,
      Emitter<StockReportState> emit,
      ) async {
    emit(StockReportLoading());

    try {
      final report = await stockReportRepository.getStockByBrand(
        brandId: event.brandId,
      );
      emit(StockReportLoaded(report));
    } catch (e) {
      emit(StockReportError("Failed to load brand wise stock report"));
    }
  }

  Future<void> _loadByCategory(
      LoadStockByCategory event,
      Emitter<StockReportState> emit,
      ) async {
    emit(StockReportLoading());

    try {
      final report = await stockReportRepository.getStockByCategory(
        categoryId: event.categoryId,
      );
      emit(StockReportLoaded(report));
    } catch (e) {
      emit(StockReportError("Failed to load category wise stock report"));
    }
  }

  Future<void> _loadByStatus(
      LoadStockByStatus event,
      Emitter<StockReportState> emit,
      ) async {
    emit(StockReportLoading());

    try {
      final report = await stockReportRepository.getStockByStatus(
        status: event.status,
      );
      emit(StockReportLoaded(report));
    } catch (e) {
      emit(StockReportError("Failed to load status wise stock report"));
    }
  }

  Future<void> _loadByBrandAndCategory(
      LoadStockByBrandAndCategory event,
      Emitter<StockReportState> emit,
      ) async {
    emit(StockReportLoading());

    try {
      final report = await stockReportRepository.getStockByBrandAndCategory(
        brandId: event.brandId,
        categoryId: event.categoryId,
      );
      emit(StockReportLoaded(report));
    } catch (e) {
      emit(StockReportError("Failed to load filtered stock report"));
    }
  }

  Future<void> _loadLowStock(
      LoadLowStockReport event,
      Emitter<StockReportState> emit,
      ) async {
    emit(StockReportLoading());

    try {
      final report = await stockReportRepository.getLowStockReport(
        threshold: event.threshold,
      );
      emit(StockReportLoaded(report));
    } catch (e) {
      emit(StockReportError("Failed to load low stock report"));
    }
  }

  Future<void> _loadOutOfStock(
      LoadOutOfStockReport event,
      Emitter<StockReportState> emit,
      ) async {
    emit(StockReportLoading());

    try {
      final report = await stockReportRepository.getOutOfStockReport();
      emit(StockReportLoaded(report));
    } catch (e) {
      emit(StockReportError("Failed to load out of stock report"));
    }
  }
}