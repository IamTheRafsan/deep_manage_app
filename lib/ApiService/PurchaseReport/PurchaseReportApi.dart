import 'package:deep_manage_app/Model/Report/PurchaseReportModel.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'PurchaseReportApi.g.dart';

@RestApi()
abstract class PurchaseReportApi {
  factory PurchaseReportApi(Dio dio, {String baseUrl}) = _PurchaseReportApi;

  @GET("/purchase-report/all")
  Future<PurchaseReportModel> getPurchaseReport();
}