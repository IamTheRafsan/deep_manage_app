import 'package:deep_manage_app/Bloc/CustomerReport/CustomerReportEvent.dart';
import 'package:deep_manage_app/Bloc/CustomerReport/CustomerReportState.dart';
import 'package:deep_manage_app/Repository/CustomerReportRepository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CustomerReportBloc
    extends Bloc<CustomerReportEvent, CustomerReportState> {
  final CustomerReportRepository customerReportRepository;

  CustomerReportBloc({required this.customerReportRepository})
    : super(CustomerReportInitial()) {
    on<LoadCustomerReport>(_loadAll);
    on<LoadCustomerReportByCustomer>(_loadByCustomer);
    on<LoadCustomerReportByDate>(_loadByDate);
    on<LoadCustomerReportByCustomerAndDate>(_loadByCustomerAndDate);
  }

  Future<void> _loadAll(
    LoadCustomerReport event,
    Emitter<CustomerReportState> emit,
  ) async {
    emit(CustomerReportLoading());

    try {
      final data = await customerReportRepository.getReport();
      emit(CustomerReportLoaded(data));
    } catch (e) {
      emit(CustomerReportError("Failed to load customer report"));
    }
  }

  Future<void> _loadByCustomer(
    LoadCustomerReportByCustomer event,
    Emitter<CustomerReportState> emit,
  ) async {
    emit(CustomerReportLoading());

    try {
      final data = await customerReportRepository.getReport(
        customerId: event.customerId,
      );
      emit(CustomerReportLoaded(data));
    } catch (e) {
      emit(CustomerReportError("Failed to load customer report"));
    }
  }

  Future<void> _loadByDate(
    LoadCustomerReportByDate event,
    Emitter<CustomerReportState> emit,
  ) async {
    emit(CustomerReportLoading());

    try {
      final data = await customerReportRepository.getReport(
        startDate: event.startDate,
        endDate: event.endDate,
      );
      emit(CustomerReportLoaded(data));
    } catch (e) {
      emit(CustomerReportError("Failed to load customer report"));
    }
  }

  Future<void> _loadByCustomerAndDate(
    LoadCustomerReportByCustomerAndDate event,
    Emitter<CustomerReportState> emit,
  ) async {
    emit(CustomerReportLoading());

    try {
      final data = await customerReportRepository.getReport(
        customerId: event.customerId,
        startDate: event.startDate,
        endDate: event.endDate,
      );
      emit(CustomerReportLoaded(data));
    } catch (e) {
      emit(CustomerReportError("Failed to load customer report"));
    }
  }
}
