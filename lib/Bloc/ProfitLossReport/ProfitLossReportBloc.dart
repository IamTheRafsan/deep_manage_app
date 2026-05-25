import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:deep_manage_app/Repository/ProfitLossReportRepository.dart';
import 'ProfitLossReportEvent.dart';
import 'ProfitLossReportState.dart';

class ProfitLossReportBloc extends Bloc<ProfitLossReportEvent, ProfitLossReportState> {
  final ProfitLossReportRepository profitLossReportRepository;

  ProfitLossReportBloc({required this.profitLossReportRepository})
      : super(const ProfitLossReportInitial()) {
    on<LoadProfitLossReport>(_loadReport);
  }

  Future<void> _loadReport(
      LoadProfitLossReport event,
      Emitter<ProfitLossReportState> emit,
      ) async {
    emit(const ProfitLossReportLoading());

    try {
      final data = await profitLossReportRepository.getReport(
        startDate: event.startDate,
        endDate: event.endDate,
        outletId: event.outletId,
        warehouseId: event.warehouseId,
        expenseCategoryId: event.expenseCategoryId,
        depositCategoryId: event.depositCategoryId,
      );

      emit(ProfitLossReportLoaded(data));
    } catch (e) {
      emit(ProfitLossReportError("Failed to load profit & loss report: ${e.toString()}"));
    }
  }
}