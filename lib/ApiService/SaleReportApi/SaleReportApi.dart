import 'package:deep_manage_app/Model/Report/SaleReportModel.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

import '../../Model/SaleReport/SaleReportModel.dart';

part 'SaleReportApi.g.dart';

@RestApi()
abstract class SaleReportApi {
  factory SaleReportApi(Dio dio, {String baseUrl}) = _SaleReportApi;

  @GET("/sale-report")
  Future<SaleReportResponseModel> getSaleReport({
    @Query("startDate") String? startDate,
    @Query("endDate") String? endDate,
    @Query("outletId") int? outletId,
    @Query("customerId") String? customerId,
    @Query("soldById") String? soldById,
    @Query("productId") int? productId,
    @Query("paymentTypeId") int? paymentTypeId,
  });
}