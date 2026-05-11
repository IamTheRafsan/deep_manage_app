import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Repository/SupplierReportRepository.dart';
import 'SupplierReportEvent.dart';
import 'SupplierReportState.dart';

class SupplierReportBloc
    extends Bloc<SupplierReportEvent, SupplierReportState> {
  final SupplierReportRepository supplierReportRepository;

  SupplierReportBloc({
    required this.supplierReportRepository,
  }) : super(SupplierReportInitial()) {
    on<LoadSupplierReportDetails>(_onLoadSupplierReportDetails);
    on<LoadSupplierReportSummary>(_onLoadSupplierReportSummary);
  }

  Future<void> _onLoadSupplierReportDetails(
      LoadSupplierReportDetails event,
      Emitter<SupplierReportState> emit,
      ) async {
    emit(SupplierReportLoading());

    try {
      final details = await supplierReportRepository.getSupplierReportDetails(
        supplierId: event.supplierId,
        productId: event.productId,
        startDate: event.startDate,
        endDate: event.endDate,
      );

      emit(SupplierReportDetailsLoaded(details));
    } on DioException catch (e) {
      emit(SupplierReportError(_handleDioError(e)));
    } catch (e) {
      emit(SupplierReportError(e.toString()));
    }
  }

  Future<void> _onLoadSupplierReportSummary(
      LoadSupplierReportSummary event,
      Emitter<SupplierReportState> emit,
      ) async {
    emit(SupplierReportLoading());

    try {
      final summary = await supplierReportRepository.getSupplierReportSummary(
        supplierId: event.supplierId,
        productId: event.productId,
        startDate: event.startDate,
        endDate: event.endDate,
      );

      emit(SupplierReportSummaryLoaded(summary));
    } on DioException catch (e) {
      emit(SupplierReportError(_handleDioError(e)));
    } catch (e) {
      emit(SupplierReportError(e.toString()));
    }
  }

  String _handleDioError(DioException e) {
    final statusCode = e.response?.statusCode;

    if (statusCode == 403) {
      return "You do not have permission to view supplier reports.";
    }

    if (statusCode == 400) {
      return "Invalid supplier report request.";
    }

    if (statusCode == 500) {
      return "Server error. Please try again later.";
    }

    return e.message ?? "Something went wrong.";
  }
}