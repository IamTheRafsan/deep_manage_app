import 'package:deep_manage_app/Bloc/CustomerReport/CustomerReportEvent.dart';
import 'package:deep_manage_app/Bloc/CustomerReport/CustomerReportState.dart';

import 'package:deep_manage_app/Repository/CustomerReportRepository.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

class CustomerReportBloc
    extends Bloc<CustomerReportEvent, CustomerReportState> {

  final CustomerReportRepository customerReportRepository;

  CustomerReportBloc({
    required this.customerReportRepository,
  }) : super(CustomerReportInitial()) {

    on<LoadCustomerReport>(_loadReport);
  }

  Future<void> _loadReport(
      LoadCustomerReport event,
      Emitter<CustomerReportState> emit,
      ) async {

    emit(CustomerReportLoading());

    try {

      if (event.reportType == "Summary") {

        final summary =
        await customerReportRepository.getSummaryReport(
          customerId: event.customerId,
          startDate: event.startDate,
          endDate: event.endDate,
        );

        emit(CustomerReportSummaryLoaded(summary));

      } else {

        final details =
        await customerReportRepository.getReport(
          customerId: event.customerId,
          startDate: event.startDate,
          endDate: event.endDate,
        );

        emit(CustomerReportDetailsLoaded(details));
      }

    } catch (e) {

      emit(
        CustomerReportError(
          "Failed to load customer report",
        ),
      );
    }
  }
}