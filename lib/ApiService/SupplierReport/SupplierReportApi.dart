import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../Model/SupplierReport/SupplierReportModel.dart';

part 'SupplierReportApi.g.dart';

@RestApi()
abstract class SupplierReportApi {
  factory SupplierReportApi(
      Dio dio, {
        String baseUrl,
      }) = _SupplierReportApi;

  @GET("/supplier-report/details")
  Future<List<SupplierReportDetailsModel>>
  getSupplierReportDetails({
    @Query("supplierId") String? supplierId,
    @Query("productId") int? productId,
    @Query("startDate") String? startDate,
    @Query("endDate") String? endDate,
  });

  @GET("/supplier-report/summary")
  Future<List<SupplierReportSummaryModel>>
  getSupplierReportSummary({
    @Query("supplierId") String? supplierId,
    @Query("productId") int? productId,
    @Query("startDate") String? startDate,
    @Query("endDate") String? endDate,
  });
}