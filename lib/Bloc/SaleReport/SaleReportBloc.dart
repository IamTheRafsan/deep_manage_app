import 'package:deep_manage_app/Bloc/SaleReport/SaleReportEvent.dart';
import 'package:deep_manage_app/Bloc/SaleReport/SaleReportState.dart';
import 'package:deep_manage_app/Repository/SaleReportRepository.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

class SaleReportBloc extends Bloc<SaleReportEvent, SaleReportState> {

  final SaleReportRepository saleReportRepository;

  SaleReportBloc({required this.saleReportRepository})
      : super(SaleReportInitial()) {

    on<FetchSaleReport>((event, emit) async {
      emit(SaleReportLoading());

      try {
        final data = await saleReportRepository.getReport();
        emit(SaleReportLoaded(data));
      } catch (e) {
        emit(SaleReportError(e.toString()));
      }
    });
  }
}
