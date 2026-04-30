import 'package:deep_manage_app/ApiService/ExpenseReport/ExpenseReportApi.dart';
import 'package:deep_manage_app/Model/Report/ExpenseReportModel.dart';

class ExpenseReportRepository {
  final ExpenseReportApi expenseReportApi;

  ExpenseReportRepository({required this.expenseReportApi});

  Future<ExpenseReportModel> getReport() {
    return expenseReportApi.getExpenseReport();
  }
}
