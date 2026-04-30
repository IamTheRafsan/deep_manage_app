import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportEvent.dart';
import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportState.dart';
import 'package:deep_manage_app/Repository/PurchaseReportRepository.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

class PurchaseReportBloc
    extends Bloc<PurchaseReportEvent, PurchaseReportState> {

  final PurchaseReportRepository purchaseReportRepository;

  PurchaseReportBloc({required this.purchaseReportRepository})
      : super(PurchaseReportInitial()) {

    on<FetchPurchaseReport>((event, emit) async {
      emit(PurchaseReportLoading());

      try {
        final data = await purchaseReportRepository.getReport();
        emit(PurchaseReportLoaded(data));
      } catch (e) {
        emit(PurchaseReportError(e.toString()));
      }
    });
  }
}