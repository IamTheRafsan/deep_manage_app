import 'package:deep_manage_app/Bloc/SupplierReport/SupplierReportEvent.dart';
import 'package:deep_manage_app/Bloc/SupplierReport/SupplierReportState.dart';
import 'package:deep_manage_app/Repository/SupplierReportRepository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SupplierReportBloc extends Bloc<SupplierReportEvent, SupplierReportState> {
  final SupplierReportRepository supplierReportRepository;

  SupplierReportBloc({required this.supplierReportRepository}) : super(SupplierReportInitial()) {
    on<FetchSupplierReport>((event, emit) async {
      emit(SupplierReportLoading());

      try {
        final data = await supplierReportRepository.getReport();
        emit(SupplierReportLoaded(data));
      } catch (e) {
        emit(SupplierReportError(e.toString()));
      }
    });
  }
}
