import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Repository/SaleReportRepository.dart';
import 'SaleReportEvent.dart';
import 'SaleReportState.dart';

class SaleReportBloc extends Bloc<SaleReportEvent, SaleReportState> {
  final SaleReportRepository saleReportRepository;

  SaleReportBloc({
    required this.saleReportRepository,
  }) : super(SaleReportInitial()) {
    on<LoadAllSaleReports>(_onLoadAllSaleReports);
    on<LoadSaleReportsByDate>(_onLoadSaleReportsByDate);
    on<LoadSaleReportsByOutlet>(_onLoadSaleReportsByOutlet);
    on<LoadSaleReportsByCustomer>(_onLoadSaleReportsByCustomer);
    on<LoadSaleReportsBySoldBy>(_onLoadSaleReportsBySoldBy);
    on<LoadSaleReportsByProduct>(_onLoadSaleReportsByProduct);
    on<LoadSaleReportsByPaymentType>(_onLoadSaleReportsByPaymentType);
  }

  Future<void> _onLoadAllSaleReports(
      LoadAllSaleReports event,
      Emitter<SaleReportState> emit,
      ) async {
    emit(SaleReportLoading());

    try {
      final report = await saleReportRepository.getAllSalesReport();
      emit(SaleReportLoaded(report));
    } catch (e) {
      emit(SaleReportError(e.toString()));
    }
  }

  Future<void> _onLoadSaleReportsByDate(
      LoadSaleReportsByDate event,
      Emitter<SaleReportState> emit,
      ) async {
    emit(SaleReportLoading());

    try {
      final report = await saleReportRepository.getSalesByDateRange(
        startDate: event.startDate,
        endDate: event.endDate,
      );
      emit(SaleReportLoaded(report));
    } catch (e) {
      emit(SaleReportError(e.toString()));
    }
  }

  Future<void> _onLoadSaleReportsByOutlet(
      LoadSaleReportsByOutlet event,
      Emitter<SaleReportState> emit,
      ) async {
    emit(SaleReportLoading());

    try {
      final report = await saleReportRepository.getSalesByOutlet(
        event.outletId,
      );
      emit(SaleReportLoaded(report));
    } catch (e) {
      emit(SaleReportError(e.toString()));
    }
  }

  Future<void> _onLoadSaleReportsByCustomer(
      LoadSaleReportsByCustomer event,
      Emitter<SaleReportState> emit,
      ) async {
    emit(SaleReportLoading());

    try {
      final report = await saleReportRepository.getSalesByCustomer(
        event.customerId,
      );
      emit(SaleReportLoaded(report));
    } catch (e) {
      emit(SaleReportError(e.toString()));
    }
  }

  Future<void> _onLoadSaleReportsBySoldBy(
      LoadSaleReportsBySoldBy event,
      Emitter<SaleReportState> emit,
      ) async {
    emit(SaleReportLoading());

    try {
      final report = await saleReportRepository.getSalesBySoldBy(
        event.soldById,
      );
      emit(SaleReportLoaded(report));
    } catch (e) {
      emit(SaleReportError(e.toString()));
    }
  }

  Future<void> _onLoadSaleReportsByProduct(
      LoadSaleReportsByProduct event,
      Emitter<SaleReportState> emit,
      ) async {
    emit(SaleReportLoading());

    try {
      final report = await saleReportRepository.getSalesByProduct(
        event.productId,
      );
      emit(SaleReportLoaded(report));
    } catch (e) {
      emit(SaleReportError(e.toString()));
    }
  }

  Future<void> _onLoadSaleReportsByPaymentType(
      LoadSaleReportsByPaymentType event,
      Emitter<SaleReportState> emit,
      ) async {
    emit(SaleReportLoading());

    try {
      final report = await saleReportRepository.getSalesByPaymentType(
        event.paymentTypeId,
      );
      emit(SaleReportLoaded(report));
    } catch (e) {
      emit(SaleReportError(e.toString()));
    }
  }
}