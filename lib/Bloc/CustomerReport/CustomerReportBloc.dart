import 'package:deep_manage_app/Bloc/CustomerReport/CustomerReportEvent.dart';
import 'package:deep_manage_app/Bloc/CustomerReport/CustomerReportState.dart';
import 'package:deep_manage_app/Repository/CustomerReportRepository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CustomerReportBloc extends Bloc<CustomerReportEvent, CustomerReportState> {
  final CustomerReportRepository customerReportRepository;

  CustomerReportBloc({required this.customerReportRepository}) : super(CustomerReportInitial()) {
    on<FetchCustomerReport>((event, emit) async {
      emit(CustomerReportLoading());

      try {
        final data = await customerReportRepository.getReport();
        emit(CustomerReportLoaded(data));
      } catch (e) {
        emit(CustomerReportError(e.toString()));
      }
    });
  }
}
