import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Repository/StockReportRepository.dart';
import '../../Utility/ErrorHandler.dart';
import 'ProductOverviewEvent.dart';
import 'ProductOverviewState.dart';

class ProductOverviewBloc extends Bloc<ProductOverviewEvent, ProductOverviewState> {
  final StockReportRepository stockReportRepository;

  ProductOverviewBloc({required this.stockReportRepository}) : super(const OverviewInitial()) {
    on<LoadOverviewProducts>(_loadProducts);
  }

  Future<void> _loadProducts(
      LoadOverviewProducts event,
      Emitter<ProductOverviewState> emit,
      ) async {
    emit(const OverviewLoading());

    try {
      final report = await stockReportRepository.getStockReport(
        page: event.page ?? 0,
        size: event.size ?? 50,
        status: event.status,
        sort: 'name,asc',
      );

      emit(OverviewLoaded(
        products: report.products,
        hasMore: !report.last,
        totalProducts: report.totalElements,
      ));
    } catch (e) {
      emit(OverviewError(ErrorHandler.parseErrorMessage(e)));
    }
  }
}
