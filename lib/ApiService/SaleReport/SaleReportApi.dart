import 'package:deep_manage_app/Model/Report/SaleReportModel.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'SaleReportApi.g.dart';

@RestApi()
abstract class SaleReportApi {
  factory SaleReportApi(Dio dio, {String baseUrl}) = _SaleReportApi;

  @GET("/sale-report/all")
  Future<SaleReportModel> getSaleReport();
}
