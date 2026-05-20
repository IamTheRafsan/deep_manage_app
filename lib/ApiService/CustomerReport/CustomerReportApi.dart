import 'package:deep_manage_app/Model/CustomerReport/CustomerReportModel.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'CustomerReportApi.g.dart';

@RestApi()
abstract class CustomerReportApi {
  factory CustomerReportApi(Dio dio, {String baseUrl,}) = _CustomerReportApi;

  @GET("/customer-report/details")
  Future<List<CustomerReportModel>> getCustomerReport({
    @Query('customerId') String? customerId,
    @Query('outletId') int? outletId,
    @Query('paymentTypeId') int? paymentTypeId,
    @Query('startDate') String? startDate,
    @Query('endDate') String? endDate,
  });

  @GET("/customer-report/summary")
  Future<List<CustomerSummaryModel>> getCustomerSummaryReport({
    @Query('customerId') String? customerId,
    @Query('outletId') int? outletId,
    @Query('paymentTypeId') int? paymentTypeId,
    @Query('startDate') String? startDate,
    @Query('endDate') String? endDate,
  });
}
