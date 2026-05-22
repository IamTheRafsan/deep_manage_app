import 'package:deep_manage_app/ApiService/ExpenseReport/ExpenseReportApi.dart';
import 'package:deep_manage_app/Model/ExpenseReport/ExpenseReportModel.dart';

class ExpenseReportRepository {
  final ExpenseReportApi expenseReportApi;

  ExpenseReportRepository({required this.expenseReportApi});

  Future<ExpenseReportModel> getReportByFilters({
    String? startDate,
    String? endDate,
    int? outletId,
    int? warehouseId,
    int? categoryId,
    int? paymentTypeId,
    String? status,
    String? userId,
    String? reference,
  }) {
    return expenseReportApi.getExpenseReportByFilters(
      startDate: startDate,
      endDate: endDate,
      outletId: outletId,
      warehouseId: warehouseId,
      categoryId: categoryId,
      paymentTypeId: paymentTypeId,
      status: status,
      userId: userId,
      reference: reference,
    );
  }


  Future<ExpenseReportModel> getReport() {
    return expenseReportApi.getExpenseReport();
  }

  Future<ExpenseReportModel> getReportByDate({
    required String startDate,
    required String endDate,
  }) {
    return expenseReportApi.getExpenseReportByDate(startDate, endDate);
  }

  Future<ExpenseReportModel> getReportByOutlet({required int outletId}) {
    return expenseReportApi.getExpenseReportByOutlet(outletId);
  }

  Future<ExpenseReportModel> getReportByWarehouse({required int warehouseId}) {
    return expenseReportApi.getExpenseReportByWarehouse(warehouseId);
  }

  Future<ExpenseReportModel> getReportByCategory({required int categoryId}) {
    return expenseReportApi.getExpenseReportByCategory(categoryId);
  }

  Future<ExpenseReportModel> getReportByPaymentType({
    required int paymentTypeId,
  }) {
    return expenseReportApi.getExpenseReportByPaymentType(paymentTypeId);
  }

  Future<ExpenseReportModel> getReportByStatus({required String status}) {
    return expenseReportApi.getExpenseReportByStatus(status);
  }

  Future<ExpenseReportModel> getReportByUser({required String userId}) {
    return expenseReportApi.getExpenseReportByUser(userId);
  }

  Future<ExpenseReportModel> getReportByDateAndOutlet({
    required String startDate,
    required String endDate,
    required int outletId,
  }) {
    return expenseReportApi.getExpenseReportByDateAndOutlet(
      startDate,
      endDate,
      outletId,
    );
  }

  Future<ExpenseReportModel> getReportByDateAndWarehouse({
    required String startDate,
    required String endDate,
    required int warehouseId,
  }) {
    return expenseReportApi.getExpenseReportByDateAndWarehouse(
      startDate,
      endDate,
      warehouseId,
    );
  }

  Future<ExpenseReportModel> getReportByDateAndCategory({
    required String startDate,
    required String endDate,
    required int categoryId,
  }) {
    return expenseReportApi.getExpenseReportByDateAndCategory(
      startDate,
      endDate,
      categoryId,
    );
  }

  Future<ExpenseReportModel> getReportByDateAndPaymentType({
    required String startDate,
    required String endDate,
    required int paymentTypeId,
  }) {
    return expenseReportApi.getExpenseReportByDateAndPaymentType(
      startDate,
      endDate,
      paymentTypeId,
    );
  }

  Future<ExpenseReportModel> getReportByDateAndStatus({
    required String startDate,
    required String endDate,
    required String status,
  }) {
    return expenseReportApi.getExpenseReportByDateAndStatus(
      startDate,
      endDate,
      status,
    );
  }

  Future<ExpenseReportModel> getReportByDateAndUser({
    required String startDate,
    required String endDate,
    required String userId,
  }) {
    return expenseReportApi.getExpenseReportByDateAndUser(
      startDate,
      endDate,
      userId,
    );
  }
}
