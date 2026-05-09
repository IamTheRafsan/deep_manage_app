import 'package:deep_manage_app/Model/customerReport/CustomerReportModel.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'CustomerReportApi.g.dart';

@RestApi()
abstract class CustomerReportApi {
  factory CustomerReportApi(Dio dio, {String baseUrl}) = _CustomerReportApi;

  @GET("/customer-report/sales")
  Future<List<CustomerReportModel>> getCustomerReport({
    @Query('customerId') String? customerId,
    @Query('startDate') String? startDate,
    @Query('endDate') String? endDate,
  });

  @GET("/customer-report/summary")
  Future<List<CustomerSummaryModel>> getCustomerSummaryReport({
    @Query('startDate') String? startDate,
    @Query('endDate') String? endDate,
  });
}
