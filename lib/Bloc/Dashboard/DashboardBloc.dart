import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:deep_manage_app/Repository/DashboardRepository.dart';
import 'DashboardEvent.dart';
import 'DashboardState.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardRepository dashboardRepository;

  DashboardBloc({required this.dashboardRepository}) : super(DashboardInitial()) {
    on<LoadDashboardSummary>((event, emit) async {
      emit(DashboardLoading());
      try {
        final summary = await dashboardRepository.getDashboardSummary();
        emit(DashboardLoaded(summary));
      } catch (e) {
        emit(DashboardError(e.toString()));
      }
    });
  }
}
