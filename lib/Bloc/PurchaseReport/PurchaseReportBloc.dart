import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportEvent.dart';
import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportState.dart';
import 'package:deep_manage_app/Repository/PurchaseReportRepository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PurchaseReportBloc
    extends Bloc<PurchaseReportEvent, PurchaseReportState> {
  final PurchaseReportRepository purchaseReportRepository;

  PurchaseReportBloc({required this.purchaseReportRepository})
      : super(PurchaseReportInitial()) {
    on<LoadPurchaseReport>(_loadReport);
  }

  Future<void> _loadReport(
      LoadPurchaseReport event,
      Emitter<PurchaseReportState> emit,
      ) async {
    emit(PurchaseReportLoading());

    try {
      final data = await purchaseReportRepository.getReport(
        startDate: event.startDate,
        endDate: event.endDate,
        warehouseId: event.warehouseId,
        supplierId: event.supplierId,
        purchasedById: event.purchasedById,
        productId: event.productId,
        paymentTypeId: event.paymentTypeId,
        reference: event.reference
      );

      emit(PurchaseReportLoaded(data));
    } catch (e) {
      emit(PurchaseReportError("Failed to load purchase report"));
    }
  }
}