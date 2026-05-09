import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportEvent.dart';
import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportState.dart';
import 'package:deep_manage_app/Repository/PurchaseReportRepository.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

class PurchaseReportBloc
    extends Bloc<PurchaseReportEvent, PurchaseReportState> {
  final PurchaseReportRepository purchaseReportRepository;

  PurchaseReportBloc({required this.purchaseReportRepository})
    : super(PurchaseReportInitial()) {
    on<LoadPurchaseReport>(_loadAll);
    on<LoadPurchaseReportByDate>(_loadByDate);
    on<LoadPurchaseReportByWarehouse>(_loadByWarehouse);
    on<LoadPurchaseReportBySupplier>(_loadBySupplier);
    on<LoadPurchaseReportByPurchasedBy>(_loadByPurchasedBy);
    on<LoadPurchaseReportByProduct>(_loadByProduct);
    on<LoadPurchaseReportByPaymentType>(_loadByPaymentType);
    on<LoadPurchaseReportByDateAndWarehouse>(_loadByDateAndWarehouse);
    on<LoadPurchaseReportByDateAndSupplier>(_loadByDateAndSupplier);
    on<LoadPurchaseReportByDateAndPurchasedBy>(_loadByDateAndPurchasedBy);
    on<LoadPurchaseReportByDateAndPaymentType>(_loadByDateAndPaymentType);
  }

  Future<void> _loadAll(
    LoadPurchaseReport event,
    Emitter<PurchaseReportState> emit,
  ) async {
    emit(PurchaseReportLoading());

    try {
      final data = await purchaseReportRepository.getReport();
      emit(PurchaseReportLoaded(data));
    } catch (e) {
      emit(PurchaseReportError("Failed to load purchase report"));
    }
  }

  Future<void> _loadByDate(
    LoadPurchaseReportByDate event,
    Emitter<PurchaseReportState> emit,
  ) async {
    emit(PurchaseReportLoading());

    try {
      final data = await purchaseReportRepository.getReportByDate(
        startDate: event.startDate,
        endDate: event.endDate,
      );
      emit(PurchaseReportLoaded(data));
    } catch (e) {
      emit(PurchaseReportError("Failed to load purchase report"));
    }
  }

  Future<void> _loadByWarehouse(
    LoadPurchaseReportByWarehouse event,
    Emitter<PurchaseReportState> emit,
  ) async {
    emit(PurchaseReportLoading());

    try {
      final data = await purchaseReportRepository.getReportByWarehouse(
        warehouseId: event.warehouseId,
      );
      emit(PurchaseReportLoaded(data));
    } catch (e) {
      emit(PurchaseReportError("Failed to load purchase report"));
    }
  }

  Future<void> _loadBySupplier(
    LoadPurchaseReportBySupplier event,
    Emitter<PurchaseReportState> emit,
  ) async {
    emit(PurchaseReportLoading());

    try {
      final data = await purchaseReportRepository.getReportBySupplier(
        supplierId: event.supplierId,
      );
      emit(PurchaseReportLoaded(data));
    } catch (e) {
      emit(PurchaseReportError("Failed to load purchase report"));
    }
  }

  Future<void> _loadByPurchasedBy(
    LoadPurchaseReportByPurchasedBy event,
    Emitter<PurchaseReportState> emit,
  ) async {
    emit(PurchaseReportLoading());

    try {
      final data = await purchaseReportRepository.getReportByPurchasedBy(
        userId: event.userId,
      );
      emit(PurchaseReportLoaded(data));
    } catch (e) {
      emit(PurchaseReportError("Failed to load purchase report"));
    }
  }

  Future<void> _loadByProduct(
    LoadPurchaseReportByProduct event,
    Emitter<PurchaseReportState> emit,
  ) async {
    emit(PurchaseReportLoading());

    try {
      final data = await purchaseReportRepository.getReportByProduct(
        productId: event.productId,
      );
      emit(PurchaseReportLoaded(data));
    } catch (e) {
      emit(PurchaseReportError("Failed to load purchase report"));
    }
  }

  Future<void> _loadByPaymentType(
    LoadPurchaseReportByPaymentType event,
    Emitter<PurchaseReportState> emit,
  ) async {
    emit(PurchaseReportLoading());

    try {
      final data = await purchaseReportRepository.getReportByPaymentType(
        paymentTypeId: event.paymentTypeId,
      );
      emit(PurchaseReportLoaded(data));
    } catch (e) {
      emit(PurchaseReportError("Failed to load purchase report"));
    }
  }

  Future<void> _loadByDateAndWarehouse(
    LoadPurchaseReportByDateAndWarehouse event,
    Emitter<PurchaseReportState> emit,
  ) async {
    emit(PurchaseReportLoading());

    try {
      final data = await purchaseReportRepository.getReportByDateAndWarehouse(
        startDate: event.startDate,
        endDate: event.endDate,
        warehouseId: event.warehouseId,
      );
      emit(PurchaseReportLoaded(data));
    } catch (e) {
      emit(PurchaseReportError("Failed to load purchase report"));
    }
  }

  Future<void> _loadByDateAndSupplier(
    LoadPurchaseReportByDateAndSupplier event,
    Emitter<PurchaseReportState> emit,
  ) async {
    emit(PurchaseReportLoading());

    try {
      final data = await purchaseReportRepository.getReportByDateAndSupplier(
        startDate: event.startDate,
        endDate: event.endDate,
        supplierId: event.supplierId,
      );
      emit(PurchaseReportLoaded(data));
    } catch (e) {
      emit(PurchaseReportError("Failed to load purchase report"));
    }
  }

  Future<void> _loadByDateAndPurchasedBy(
    LoadPurchaseReportByDateAndPurchasedBy event,
    Emitter<PurchaseReportState> emit,
  ) async {
    emit(PurchaseReportLoading());

    try {
      final data = await purchaseReportRepository.getReportByDateAndPurchasedBy(
        startDate: event.startDate,
        endDate: event.endDate,
        userId: event.userId,
      );
      emit(PurchaseReportLoaded(data));
    } catch (e) {
      emit(PurchaseReportError("Failed to load purchase report"));
    }
  }

  Future<void> _loadByDateAndPaymentType(
    LoadPurchaseReportByDateAndPaymentType event,
    Emitter<PurchaseReportState> emit,
  ) async {
    emit(PurchaseReportLoading());

    try {
      final data = await purchaseReportRepository.getReportByDateAndPaymentType(
        startDate: event.startDate,
        endDate: event.endDate,
        paymentTypeId: event.paymentTypeId,
      );
      emit(PurchaseReportLoaded(data));
    } catch (e) {
      emit(PurchaseReportError("Failed to load purchase report"));
    }
  }
}
