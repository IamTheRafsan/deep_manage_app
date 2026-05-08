import 'package:deep_manage_app/Model/Report/CustomerReportModel.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'CustomerReportApi.g.dart';

@RestApi()
abstract class CustomerReportApi {
  factory CustomerReportApi(Dio dio, {String baseUrl}) = _CustomerReportApi;

  @GET("/customer-report/sales")
  Future<List<CustomerReportModel>> getCustomerReport();
}
