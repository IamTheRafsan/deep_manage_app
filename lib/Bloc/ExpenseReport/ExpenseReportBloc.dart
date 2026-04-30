import 'package:deep_manage_app/Bloc/ExpenseReport/ExpenseReportEvent.dart';
import 'package:deep_manage_app/Bloc/ExpenseReport/ExpenseReportState.dart';
import 'package:deep_manage_app/Repository/ExpenseReportRepository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExpenseReportBloc extends Bloc<ExpenseReportEvent, ExpenseReportState> {
  final ExpenseReportRepository expenseReportRepository;

  ExpenseReportBloc({required this.expenseReportRepository}) : super(ExpenseReportInitial()) {
    on<FetchExpenseReport>((event, emit) async {
      emit(ExpenseReportLoading());

      try {
        final data = await expenseReportRepository.getReport();
        emit(ExpenseReportLoaded(data));
      } catch (e) {
        emit(ExpenseReportError(e.toString()));
      }
    });
  }
}
