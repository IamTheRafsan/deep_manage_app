import 'package:deep_manage_app/Model/ExpenseReport/ExpenseReportModel.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'ExpenseReportApi.g.dart';

@RestApi()
abstract class ExpenseReportApi {
  factory ExpenseReportApi(Dio dio, {String baseUrl}) = _ExpenseReportApi;


  @GET("/expense-report")
  Future<ExpenseReportModel> getExpenseReportByFilters({
    @Query("startDate") String? startDate,
    @Query("endDate") String? endDate,
    @Query("outletId") int? outletId,
    @Query("warehouseId") int? warehouseId,
    @Query("categoryId") int? categoryId,
    @Query("paymentTypeId") int? paymentTypeId,
    @Query("status") String? status,
    @Query("userId") String? userId,
    @Query("reference") String? reference,
  });

  @GET("/expense-report/all")
  Future<ExpenseReportModel> getExpenseReport();

  @GET("/expense-report/by-date")
  Future<ExpenseReportModel> getExpenseReportByDate(
    @Query('startDate') String startDate,
    @Query('endDate') String endDate,
  );

  @GET("/expense-report/by-outlet/{outletId}")
  Future<ExpenseReportModel> getExpenseReportByOutlet(
    @Path('outletId') int outletId,
  );

  @GET("/expense-report/by-warehouse/{warehouseId}")
  Future<ExpenseReportModel> getExpenseReportByWarehouse(
    @Path('warehouseId') int warehouseId,
  );

  @GET("/expense-report/by-category/{categoryId}")
  Future<ExpenseReportModel> getExpenseReportByCategory(
    @Path('categoryId') int categoryId,
  );

  @GET("/expense-report/by-payment-type/{paymentTypeId}")
  Future<ExpenseReportModel> getExpenseReportByPaymentType(
    @Path('paymentTypeId') int paymentTypeId,
  );

  @GET("/expense-report/by-status/{status}")
  Future<ExpenseReportModel> getExpenseReportByStatus(
    @Path('status') String status,
  );

  @GET("/expense-report/by-user/{userId}")
  Future<ExpenseReportModel> getExpenseReportByUser(
    @Path('userId') String userId,
  );

  @GET("/expense-report/by-date-outlet")
  Future<ExpenseReportModel> getExpenseReportByDateAndOutlet(
    @Query('startDate') String startDate,
    @Query('endDate') String endDate,
    @Query('outletId') int outletId,
  );

  @GET("/expense-report/by-date-warehouse")
  Future<ExpenseReportModel> getExpenseReportByDateAndWarehouse(
    @Query('startDate') String startDate,
    @Query('endDate') String endDate,
    @Query('warehouseId') int warehouseId,
  );

  @GET("/expense-report/by-date-category")
  Future<ExpenseReportModel> getExpenseReportByDateAndCategory(
    @Query('startDate') String startDate,
    @Query('endDate') String endDate,
    @Query('categoryId') int categoryId,
  );

  @GET("/expense-report/by-date-payment-type")
  Future<ExpenseReportModel> getExpenseReportByDateAndPaymentType(
    @Query('startDate') String startDate,
    @Query('endDate') String endDate,
    @Query('paymentTypeId') int paymentTypeId,
  );

  @GET("/expense-report/by-date-status")
  Future<ExpenseReportModel> getExpenseReportByDateAndStatus(
    @Query('startDate') String startDate,
    @Query('endDate') String endDate,
    @Query('status') String status,
  );

  @GET("/expense-report/by-date-user")
  Future<ExpenseReportModel> getExpenseReportByDateAndUser(
    @Query('startDate') String startDate,
    @Query('endDate') String endDate,
    @Query('userId') String userId,
  );
}
