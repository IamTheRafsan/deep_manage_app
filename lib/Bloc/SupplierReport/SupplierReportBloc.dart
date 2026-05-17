import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Repository/SupplierReportRepository.dart';
import 'SupplierReportEvent.dart';
import 'SupplierReportState.dart';


class SupplierReportBloc
    extends Bloc<SupplierReportEvent, SupplierReportState> {
  final SupplierReportRepository supplierReportRepository;

  SupplierReportBloc({required this.supplierReportRepository})
      : super(SupplierReportInitial()) {
    on<LoadSupplierReport>(_loadReport);
  }

  Future<void> _loadReport(
      LoadSupplierReport event,
      Emitter<SupplierReportState> emit,
      ) async {
    emit(SupplierReportLoading());

    try {
      if (event.reportType == "Details") {
        final data = await supplierReportRepository.getSupplierReportDetails(
          supplierId: event.supplierId,
          productId: event.productId,
          startDate: event.startDate,
          endDate: event.endDate,
        );

        emit(SupplierReportDetailsLoaded(data));
      } else {
        final data = await supplierReportRepository.getSupplierReportSummary(
          supplierId: event.supplierId,
          productId: event.productId,
          startDate: event.startDate,
          endDate: event.endDate,
        );

        emit(SupplierReportSummaryLoaded(data));
      }
    } catch (e) {
      emit(SupplierReportError("Failed to load supplier report"));
    }
  }
}