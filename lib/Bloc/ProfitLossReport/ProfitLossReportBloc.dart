import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Repository/ProfitLossReportRepository.dart';
import 'ProfitLossReportEvent.dart';
import 'ProfitLossReportState.dart';

class ProfitLossReportBloc
    extends Bloc<ProfitLossReportEvent, ProfitLossReportState> {
  final ProfitLossReportRepository repository;

  ProfitLossReportBloc({
    required this.repository,
  }) : super(ProfitLossReportInitial()) {
    on<LoadOverallProfitLoss>(_loadOverall);
    on<LoadProfitLossByDate>(_loadByDate);
    on<LoadProfitLossByOutlet>(_loadByOutlet);
    on<LoadProfitLossByDateAndOutlet>(_loadByDateAndOutlet);
  }

  Future<void> _loadOverall(
      LoadOverallProfitLoss event,
      Emitter<ProfitLossReportState> emit,
      ) async {
    emit(ProfitLossReportLoading());

    try {
      final report = await repository.getOverallProfitLoss();
      emit(ProfitLossReportLoaded(report));
    } catch (e) {
      emit(ProfitLossReportError('Failed to load profit loss report'));
    }
  }

  Future<void> _loadByDate(
      LoadProfitLossByDate event,
      Emitter<ProfitLossReportState> emit,
      ) async {
    emit(ProfitLossReportLoading());

    try {
      final report = await repository.getProfitLossByDateRange(
        startDate: event.startDate,
        endDate: event.endDate,
      );
      emit(ProfitLossReportLoaded(report));
    } catch (e) {
      emit(ProfitLossReportError('Failed to load date wise profit loss report'));
    }
  }

  Future<void> _loadByOutlet(
      LoadProfitLossByOutlet event,
      Emitter<ProfitLossReportState> emit,
      ) async {
    emit(ProfitLossReportLoading());

    try {
      final report = await repository.getProfitLossByOutlet(
        outletId: event.outletId,
      );
      emit(ProfitLossReportLoaded(report));
    } catch (e) {
      emit(ProfitLossReportError('Failed to load outlet wise profit loss report'));
    }
  }

  Future<void> _loadByDateAndOutlet(
      LoadProfitLossByDateAndOutlet event,
      Emitter<ProfitLossReportState> emit,
      ) async {
    emit(ProfitLossReportLoading());

    try {
      final report = await repository.getProfitLossByDateAndOutlet(
        startDate: event.startDate,
        endDate: event.endDate,
        outletId: event.outletId,
      );
      emit(ProfitLossReportLoaded(report));
    } catch (e) {
      emit(ProfitLossReportError('Failed to load filtered profit loss report'));
    }
  }
}