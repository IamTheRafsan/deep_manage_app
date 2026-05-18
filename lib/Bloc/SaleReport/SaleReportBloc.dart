import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Repository/SaleReportRepository.dart';
import 'SaleReportEvent.dart';
import 'SaleReportState.dart';

class SaleReportBloc extends Bloc<SaleReportEvent, SaleReportState> {
  final SaleReportRepository saleReportRepository;

  SaleReportBloc({required this.saleReportRepository})
      : super(const SaleReportInitial()) {
    on<LoadSaleReport>(_loadReport);
  }

  Future<void> _loadReport(
      LoadSaleReport event,
      Emitter<SaleReportState> emit,
      ) async {
    emit(const SaleReportLoading());

    try {
      final data = await saleReportRepository.getReport(
        startDate: event.startDate,
        endDate: event.endDate,
        outletId: event.outletId,
        customerId: event.customerId,
        soldById: event.soldById,
        productId: event.productId,
        paymentTypeId: event.paymentTypeId,
      );

      emit(SaleReportLoaded(data));
    } catch (e) {
      emit(SaleReportError("Failed to load sale report: ${e.toString()}"));
    }
  }
}