import 'package:deep_manage_app/Model/Report/ExpenseReportModel.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'ExpenseReportApi.g.dart';

@RestApi()
abstract class ExpenseReportApi {
  factory ExpenseReportApi(Dio dio, {String baseUrl}) = _ExpenseReportApi;

  @GET("/expense-report/all")
  Future<ExpenseReportModel> getExpenseReport();
}
