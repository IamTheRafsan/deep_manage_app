import 'package:deep_manage_app/Model/Report/SupplierReportModel.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/http.dart';
import 'package:retrofit/error_logger.dart';

part 'SupplierReportApi.g.dart';

@RestApi()
abstract class SupplierReportApi {
  factory SupplierReportApi(Dio dio, {String baseUrl}) = _SupplierReportApi;

  @GET("/supplier-report/details")
  Future<List<SupplierReportModel>> getSupplierReport();
}
